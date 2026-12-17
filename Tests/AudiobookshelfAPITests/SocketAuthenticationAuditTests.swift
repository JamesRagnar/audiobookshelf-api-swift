import AudiobookshelfAPI
import Foundation
import RagnarSocketIO
import Testing

@Suite
struct SocketAuthenticationAuditTests {

    @Test("Credential changes wait for the earlier reply before emitting the newest token", .timeLimit(.minutes(1)))
    func serializedAuthentication() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(to: #require(URL(string: "https://example.invalid")), token: "credential-a")
        await client.pushStatus(.connected)
        try await waitForTokens(["credential-a"], client: client)
        try await session.updateToken("credential-b")
        try await session.updateToken("credential-c")
        #expect(try await client.emittedAuthTokens() == ["credential-a"])
        try await client.pushEvent(named: "init", payload: InitPayload(userId: "user-a", username: "alice"))
        try await waitForTokens(["credential-a", "credential-c"], client: client)
        #expect(await state(session) == .authenticating)
        try await client.pushEvent(named: "init", payload: InitPayload(userId: "user-a", username: "alice"))
        try await waitForState(.authenticated(connectionID: 1, userID: "user-a", username: "alice"), session: session)
        await session.invalidate()
    }

    @Test("A different account requires a fresh session", .timeLimit(.minutes(1)))
    func accountChangesDisconnect() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(to: #require(URL(string: "https://example.invalid")), token: "credential-a")
        await client.pushStatus(.connected)
        try await waitForTokens(["credential-a"], client: client)
        try await client.pushEvent(named: "init", payload: InitPayload(userId: "user-a", username: "alice"))
        try await waitForState(.authenticated(connectionID: 1, userID: "user-a", username: "alice"), session: session)
        await #expect(throws: ABSSocketSession.LifecycleError.requiresNewSession) {
            try await session.connect(to: #require(URL(string: "https://other.invalid")), token: "other-root")
        }
        try await session.updateToken("credential-b")
        try await client.pushEvent(named: "init", payload: InitPayload(userId: "user-b", username: "bob"))
        for _ in 0..<200 {
            if await client.disconnectCount > 0 { break }
            try await Task.sleep(for: .milliseconds(1))
        }
        #expect(await client.disconnectCount == 1)
        await #expect(throws: ABSSocketSession.LifecycleError.requiresNewSession) {
            try await session.updateToken("credential-c")
        }
        await session.invalidate()
    }

    @Test("Observation tasks do not retain a dropped session", .timeLimit(.minutes(1)))
    func observationLifetime() async throws {
        let client = TestSocketClient()
        var session: ABSSocketSession? = ABSSocketSession(client: client)
        weak var weakSession = session
        var states = try #require(await session?.authStateUpdates()).makeAsyncIterator()
        #expect(await states.next() == .unauthenticated)
        try await session?.connect(to: #require(URL(string: "https://example.invalid")), token: "credential-a")
        session = nil
        for _ in 0..<200 {
            if weakSession == nil { break }
            try await Task.sleep(for: .milliseconds(1))
        }
        #expect(weakSession == nil)
        #expect(await states.next() == nil)
        weakSession = nil
        await client.invalidate()
    }

    @Test("Raw auth emission cannot bypass session authentication serialization")
    func manualAuthenticationIsReserved() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        await #expect(throws: ABSSocketSession.LifecycleError.authenticationManagedBySession) {
            try await session.emit(AuthEvent.self, "untracked-credential")
        }
        #expect(try await client.emittedAuthTokens().isEmpty)
        await session.invalidate()
    }

    @Test("Underlying client invalidation finishes session state observation", .timeLimit(.minutes(1)))
    func externalClientInvalidationIsTerminal() async throws {
        let client = TestSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(to: #require(URL(string: "https://example.invalid")), token: "credential")
        var states = await session.authStateUpdates().makeAsyncIterator()
        #expect(await states.next() == .unauthenticated)
        await client.invalidate()
        #expect(await states.next() == nil)
        await #expect(throws: SocketIOError.invalidated) {
            try await session.connect(to: #require(URL(string: "https://example.invalid")), token: "credential")
        }
        await #expect(throws: SocketIOError.invalidated) { try await session.updateToken("credential") }
    }

    private func state(_ session: ABSSocketSession) async -> ABSSocketSession.AuthState? {
        var states = await session.authStateUpdates().makeAsyncIterator()
        return await states.next()
    }

    private func waitForState(_ expected: ABSSocketSession.AuthState, session: ABSSocketSession) async throws {
        for _ in 0..<200 {
            if await state(session) == expected { return }
            try await Task.sleep(for: .milliseconds(1))
        }
        Issue.record("Authentication did not reach \(expected)")
    }

    private func waitForTokens(_ tokens: [String], client: TestSocketClient) async throws {
        for _ in 0..<200 {
            if try await client.emittedAuthTokens() == tokens { return }
            try await Task.sleep(for: .milliseconds(1))
        }
        Issue.record("Authentication tokens did not become \(tokens)")
    }
}
