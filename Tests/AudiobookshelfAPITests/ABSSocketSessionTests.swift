import AudiobookshelfAPI
import Foundation
import RagnarSocketIO
import Testing

@Suite("ABSSocketSession Tests")
struct ABSSocketSessionTests {

    @Test(arguments: ["opaque-access-token", "opaque-api-key-JWT"])
    func bearerCredentialsTravelUnmodifiedThroughAuthentication(token: String) async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(to: #require(URL(string: "https://example.invalid")), token: token)
        await client.pushStatus(.connected)
        try await waitForAuthTokens([token], from: client)
        #expect(try await client.emittedAuthTokens() == [token])
        try await client.pushEvent(
            named: InitEvent.name, payload: InitPayload(userId: "user-1", username: "reader")
        )
        try await waitForAuthState(
            .authenticated(connectionID: 1, userID: "user-1", username: "reader"), from: session
        )
        await session.invalidate()
    }

    @Test("observers are installed before the first connection")
    func observersPrecedeConnection() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)

        try await session.connect(
            to: #require(URL(string: "https://example.com")),
            token: "token"
        )

        #expect(await client.observersInstalledAtFirstConnect)
    }

    @Test("root and RouterBasePath URLs pass through server endpoints")
    func serverURLsPassThrough() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        let rootURL = try #require(URL(string: "https://example.com"))
        let routedURL = try #require(URL(string: "http://example.com/audiobookshelf"))

        try await session.connect(to: rootURL, token: "first")
        let routedClient = TestSocketClient()
        let routedSession = ABSSocketSession(client: routedClient)
        try await routedSession.connect(to: routedURL, token: "second")

        #expect(await client.requestedEndpoints == [.server(rootURL)])
        #expect(await routedClient.requestedEndpoints == [.server(routedURL)])
        #expect(await client.connectionGenerations == 1)
        await session.invalidate()
        await routedSession.invalidate()
    }

    @Test("auth emits only after connected and init gates success")
    func connectionAndInitGateAuthentication() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(
            to: #require(URL(string: "https://example.com")),
            token: "token-1"
        )

        #expect(try await client.emittedAuthTokens().isEmpty)

        await client.pushStatus(.connected)
        try await waitForAuthTokens(["token-1"], from: client)
        #expect(await currentAuthState(of: session) == .authenticating)

        try await client.pushEvent(
            named: InitEvent.name,
            payload: InitPayload(userId: "user-1", username: "alice")
        )

        try await waitForAuthState(
            .authenticated(
                connectionID: 1,
                userID: "user-1",
                username: "alice"
            ),
            from: session
        )
    }

    @Test("auth failure keeps transport available for token retry")
    func authFailureAllowsTokenRetry() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(
            to: #require(URL(string: "https://example.com")),
            token: "bad-token"
        )
        await client.pushStatus(.connected)
        try await waitForAuthTokens(["bad-token"], from: client)

        try await client.pushEvent(
            named: "auth_failed",
            payload: AuthFailurePayload(message: "invalid token")
        )
        try await waitForAuthState(
            .failed(message: "invalid token"),
            from: session
        )

        try await session.updateToken("good-token")

        #expect(try await client.emittedAuthTokens() == ["bad-token", "good-token"])
        #expect(await currentAuthState(of: session) == .authenticating)
        #expect(await client.connectionGenerations == 1)
    }

    @Test("same URL token change retries without a new transport generation")
    func sameURLTokenChangeRetriesAuthentication() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        let serverURL = try #require(URL(string: "https://example.com"))
        try await session.connect(to: serverURL, token: "token-1")
        await client.pushStatus(.connected)
        try await waitForAuthTokens(["token-1"], from: client)

        try await session.connect(to: serverURL, token: "token-2")

        #expect(try await client.emittedAuthTokens() == ["token-1"])
        try await client.pushEvent(named: InitEvent.name, payload: InitPayload(userId: "user-1", username: "alice"))
        try await waitForAuthTokens(["token-1", "token-2"], from: client)
        #expect(await client.connectionGenerations == 1)
    }

    @Test("reconnect authenticates again with a new connection identity")
    func reconnectChangesAuthenticatedConnectionIdentity() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(
            to: #require(URL(string: "https://example.com")),
            token: "token-1"
        )
        await client.pushStatus(.connected)
        try await waitForAuthTokens(["token-1"], from: client)
        try await client.pushEvent(
            named: InitEvent.name,
            payload: InitPayload(userId: "user-1", username: "alice")
        )
        try await waitForAuthState(
            .authenticated(connectionID: 1, userID: "user-1", username: "alice"),
            from: session
        )

        await client.pushStatus(.reconnecting(attempt: 1))
        await client.pushStatus(.connected)
        try await waitForAuthTokens(["token-1", "token-1"], from: client)
        try await client.pushEvent(
            named: InitEvent.name,
            payload: InitPayload(userId: "user-1", username: "alice")
        )

        try await waitForAuthState(
            .authenticated(connectionID: 2, userID: "user-1", username: "alice"),
            from: session
        )
    }

    @Test("switching servers requires a fresh session")
    func switchingServersRequiresFreshSession() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(
            to: #require(URL(string: "https://one.example.com")), token: "first"
        )
        await #expect(throws: ABSSocketSession.LifecycleError.requiresNewSession) {
            try await session.connect(
                to: #require(URL(string: "https://two.example.com/base")), token: "second"
            )
        }
        #expect(await client.connectionGenerations == 1)
        await session.invalidate()
    }

}
extension ABSSocketSessionTests {

    @Test("disconnect preserves typed event subscriptions")
    func disconnectPreservesEventSubscriptions() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        let stream = await session.events(for: TestSocketEvent.self)
        var iterator = stream.makeAsyncIterator()
        let serverURL = try #require(URL(string: "https://example.com"))

        try await session.connect(to: serverURL, token: "first")
        await session.disconnect()
        try await session.connect(to: serverURL, token: "second")
        try await client.pushEvent(
            named: TestSocketEvent.name,
            payload: TestSocketEvent.Schema(value: "after reconnect")
        )

        #expect(try await iterator.next() == .init(value: "after reconnect"))
        #expect(await client.disconnectCount == 1)
        #expect(await currentAuthState(of: session) == .unauthenticated)
    }

    @Test("session emit methods preserve transport errors")
    func emitErrorsRemainThrown() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        await client.setEmitError(TestSocketClient.TestError.emitFailed)

        await #expect(throws: TestSocketClient.TestError.emitFailed) {
            try await session.emit(
                TestClientEvent.self,
                .init(value: "payload")
            )
        }
        await #expect(throws: TestSocketClient.TestError.emitFailed) {
            try await session.emit(EmptyTestClientEvent.self)
        }
    }

    @Test("token auth emit failures remain thrown")
    func tokenAuthEmitErrorsRemainThrown() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(
            to: #require(URL(string: "https://example.com")),
            token: "token-1"
        )
        await client.pushStatus(.connected)
        try await waitForAuthTokens(["token-1"], from: client)
        try await client.pushEvent(named: InitEvent.name, payload: InitPayload(userId: "user-1", username: "alice"))
        try await waitForAuthState(.authenticated(connectionID: 1, userID: "user-1", username: "alice"), from: session)
        await client.setEmitError(TestSocketClient.TestError.emitFailed)

        await #expect(throws: TestSocketClient.TestError.emitFailed) {
            try await session.updateToken("token-2")
        }
        #expect(await client.disconnectCount == 1)
        #expect(await currentAuthState(of: session) != .authenticated(
            connectionID: 1, userID: "user-1", username: "alice"
        ))
    }

    @Test("endpoint validation errors remain thrown")
    func endpointErrorsRemainThrown() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        await client.setConnectError(SocketIOProtocolError.invalidEndpoint)

        await #expect(throws: SocketIOProtocolError.invalidEndpoint) {
            try await session.connect(
                to: #require(URL(string: "file:///tmp/server")),
                token: "token"
            )
        }
        #expect(await currentAuthState(of: session) == .unauthenticated)
    }

    @Test("lossless stream overflow remains observable")
    func losslessOverflowRemainsObservable() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        let stream = await session.events(
            for: TestSocketEvent.self,
            policy: try .lossless(capacity: 1)
        )
        var iterator = stream.makeAsyncIterator()

        #expect(try await client.pushEvent(
            named: TestSocketEvent.name,
            payload: TestSocketEvent.Schema(value: "first")
        ))
        #expect(try await !client.pushEvent(
            named: TestSocketEvent.name,
            payload: TestSocketEvent.Schema(value: "second")
        ))
        #expect(try await iterator.next() == .init(value: "first"))
        await #expect(throws: SocketIOError.bufferOverflow(eventName: TestSocketEvent.name)) {
            try await iterator.next()
        }
    }

    @Test("default application streams discard malformed events")
    func defaultStreamsDiscardMalformedEvents() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        let stream = await session.events(for: TestSocketEvent.self)
        var iterator = stream.makeAsyncIterator()

        #expect(try await client.pushEvent(
            named: TestSocketEvent.name,
            payload: "malformed"
        ))
        #expect(try await client.pushEvent(
            named: TestSocketEvent.name,
            payload: TestSocketEvent.Schema(value: "valid")
        ))

        #expect(try await iterator.next() == .init(value: "valid"))
        #expect(await client.eventSubscriptionPolicies[TestSocketEvent.name] == [.bounded])
        #expect(await client.eventSubscriptionCount(named: TestSocketEvent.name) == 1)
    }

    @Test("invalidate finishes session and event streams")
    func invalidateFinishesStreams() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(
            to: #require(URL(string: "https://example.com")),
            token: "token"
        )
        await client.pushStatus(.connected)
        try await waitForAuthTokens(["token"], from: client)
        try await client.pushEvent(
            named: InitEvent.name,
            payload: InitPayload(userId: "user-1", username: "alice")
        )
        try await waitForAuthState(
            .authenticated(connectionID: 1, userID: "user-1", username: "alice"),
            from: session
        )
        let authStates = await session.authStateUpdates()
        var authIterator = authStates.makeAsyncIterator()
        let events = await session.events(for: TestSocketEvent.self)
        var eventIterator = events.makeAsyncIterator()
        #expect(
            await authIterator.next()
                == .authenticated(connectionID: 1, userID: "user-1", username: "alice")
        )

        await session.invalidate()

        #expect(await authIterator.next() == .unauthenticated)
        #expect(await authIterator.next() == nil)
        await #expect(throws: SocketIOError.invalidated) {
            try await eventIterator.next()
        }
        var terminalIterator = await session.authStateUpdates().makeAsyncIterator()
        #expect(await terminalIterator.next() == .unauthenticated)
        #expect(await terminalIterator.next() == nil)
        #expect(await client.invalidateCount == 1)
    }

    @Test("status updates expose transport state separately")
    func statusUpdatesExposeTransportState() async {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        let statuses = await session.statusUpdates()
        var iterator = statuses.makeAsyncIterator()

        #expect(await iterator.next() == .disconnected)
        await client.pushStatus(.reconnecting(attempt: 2))
        #expect(await iterator.next() == .reconnecting(attempt: 2))
        #expect(await currentAuthState(of: session) == .unauthenticated)
    }

    private func currentAuthState(of session: ABSSocketSession) async -> ABSSocketSession.AuthState? {
        var iterator = await session.authStateUpdates().makeAsyncIterator()
        return await iterator.next()
    }

    private func waitForAuthState(
        _ expected: ABSSocketSession.AuthState,
        from session: ABSSocketSession
    ) async throws {
        for _ in 0..<100 {
            if await currentAuthState(of: session) == expected {
                return
            }
            await Task.yield()
        }
        Issue.record("Auth state did not become \(expected)")
    }

    private func waitForAuthTokens(
        _ expected: [String],
        from client: TestSocketClient
    ) async throws {
        for _ in 0..<100 {
            if try await client.emittedAuthTokens() == expected {
                return
            }
            await Task.yield()
        }
        Issue.record("Auth tokens did not become \(expected)")
    }
}
