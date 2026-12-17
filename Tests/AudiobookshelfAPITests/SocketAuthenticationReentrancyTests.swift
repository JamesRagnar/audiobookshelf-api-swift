import AudiobookshelfAPI
import Foundation
import RagnarSocketIO
import Testing

@Suite
struct SocketAuthenticationReentrancyTests {

    @Test(
        "An uncertain authentication send closes transport and retains the newest credential",
        .timeLimit(.minutes(1))
    )
    func failedSendRetainsQueuedCredential() async throws {
        let client = GatedAuthenticationSocketClient()
        let session = ABSSocketSession(client: client)
        try await session.connect(to: #require(URL(string: "https://example.invalid")), token: "credential-a")
        await client.pushStatus(.connected)
        await client.waitForAuthenticationSend()

        try await session.updateToken("credential-b")
        #expect(await client.authTokens == ["credential-a"])
        await client.failAuthenticationSend()
        try await waitForDisconnect(client)
        #expect(await client.disconnectCount == 1)

        // The caller starts a fresh transport after the failed send. Status delivery models
        // that reconnect without replacing the session's stored desired credential.
        try await client.connect(to: .server(#require(URL(string: "https://example.invalid"))))
        await client.pushStatus(.connected)
        for _ in 0..<200 {
            if await client.authTokens == ["credential-a", "credential-b"] { break }
            try await Task.sleep(for: .milliseconds(1))
        }
        #expect(await client.authTokens == ["credential-a", "credential-b"])
        await session.invalidate()
    }

    private func waitForDisconnect(_ client: GatedAuthenticationSocketClient) async throws {
        for _ in 0..<200 {
            if await client.disconnectCount > 0 { return }
            try await Task.sleep(for: .milliseconds(1))
        }
        Issue.record("An uncertain authentication send did not disconnect its transport")
    }
}

/// Owns synchronous protocol witnesses locally so only the asynchronous send can suspend.
private actor GatedAuthenticationSocketClient: SocketClient {

    enum SendFailure: Error { case uncertainDelivery }

    private var status: SocketConnectionStatus = .disconnected
    private var statusContinuations: [AsyncStream<SocketConnectionStatus>.Continuation] = []
    private var finishEvents: [@Sendable () -> Void] = []
    private var sendGate: CheckedContinuation<Void, any Error>?
    private var sendStartedWaiters: [CheckedContinuation<Void, Never>] = []
    private var firstSendStarted = false
    private var shouldGateNextSend = true
    private(set) var disconnectCount = 0
    private(set) var authTokens: [String] = []

    func connect(to endpoint: SocketIOEndpoint) throws {
        _ = endpoint
        pushStatus(.connecting)
    }

    func disconnect() {
        disconnectCount += 1
        pushStatus(.disconnected)
    }

    func invalidate() {
        pushStatus(.invalidated)
        for continuation in statusContinuations { continuation.finish() }
        statusContinuations.removeAll()
        for finish in finishEvents { finish() }
        finishEvents.removeAll()
        sendGate?.resume(throwing: CancellationError())
        sendGate = nil
    }

    func emit<Event: EmittableSocketEvent>(_ event: Event.Type, _ payload: Event.Schema) async throws {
        guard event.name == "auth" else { return }
        let arguments = try Event.encode(payload, using: JSONEncoder())
        let token = try #require(arguments.first).decode(String.self)
        authTokens.append(token)
        guard shouldGateNextSend else { return }
        shouldGateNextSend = false
        try await withCheckedThrowingContinuation { continuation in
            sendGate = continuation
            firstSendStarted = true
            for waiter in sendStartedWaiters { waiter.resume() }
            sendStartedWaiters.removeAll()
        }
    }

    func emit<Event: EmittableSocketEvent>(_ event: Event.Type) async throws where Event.Schema == SocketEmptyBody {
        try await emit(event, SocketEmptyBody())
    }

    func events<Event: SocketEvent>(for event: Event.Type, policy: SocketStreamPolicy?) -> SocketEventStream<Event> {
        let source = SocketEventStream<Event>.makeStream(policy: policy ?? event.defaultStreamPolicy)
        finishEvents.append { source.finish(throwing: SocketIOError.invalidated) }
        return source.stream
    }

    func statusUpdates() -> AsyncStream<SocketConnectionStatus> {
        let (stream, continuation) = AsyncStream<SocketConnectionStatus>.makeStream(
            bufferingPolicy: .bufferingNewest(1)
        )
        continuation.yield(status)
        statusContinuations.append(continuation)
        return stream
    }

    func pushStatus(_ newStatus: SocketConnectionStatus) {
        status = newStatus
        for continuation in statusContinuations { continuation.yield(newStatus) }
    }

    func waitForAuthenticationSend() async {
        guard !firstSendStarted else { return }
        await withCheckedContinuation { sendStartedWaiters.append($0) }
    }

    func failAuthenticationSend() {
        sendGate?.resume(throwing: SendFailure.uncertainDelivery)
        sendGate = nil
    }
}
