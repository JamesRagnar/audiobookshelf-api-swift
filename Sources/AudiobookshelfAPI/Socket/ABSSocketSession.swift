import Foundation
import RagnarSocketIO

/// Owns the Audiobookshelf-specific endpoint and authentication lifecycle for a Socket.IO client.
public actor ABSSocketSession {
    // MARK: - Public Types

    /// The current Audiobookshelf application-authentication state.
    public enum AuthState: Sendable, Equatable {
        /// No server authentication is currently established.
        case unauthenticated

        /// The session is waiting for the server to accept or reject a credential.
        case authenticating

        /// The server accepted the account on this connection.
        ///
        /// `connectionID` changes after each authenticated reconnect; same-account token renewal preserves it.
        case authenticated(
            connectionID: UInt64,
            userID: String,
            username: String
        )

        /// Authentication or its observation failed, with a diagnostic message.
        case failed(message: String)
    }

    /// Lifecycle misuse detected by the service session wrapper.
    public enum LifecycleError: Error, Sendable, Equatable {
        /// The server URL or account changed, or this session previously detected an account change.
        /// Create a new client and session for the new context.
        case requiresNewSession

        /// An `auth` event was emitted manually; use ``connect(to:token:)`` or ``updateToken(_:)`` instead.
        case authenticationManagedBySession
    }

    // MARK: - Private State

    let client: any SocketClient
    private var authenticationToken: String?
    private var authenticationAttemptID: UUID?
    private var sessionUserID: String?
    private var sessionServerURL: URL?
    private var requiresNewSession = false
    private var authenticationFailureMessage: String?
    private var credentialRevision: UInt64 = 0
    private var connectionIntentID: UUID?
    private var currentToken: String?
    private var currentServerURL: URL?
    private var isConnected = false
    var isInvalidated = false
    private var transportConnectionID: UInt64 = 0
    private var authenticatedTransportConnectionID: UInt64?
    private var authenticatedConnectionID: UInt64 = 0
    private var authState: AuthState = .unauthenticated

    var statusObserverTask: Task<Void, Never>?
    var initObserverTask: Task<Void, Never>?
    var initObserverID: UUID?
    var authFailedObserverTask: Task<Void, Never>?
    var authFailedObserverID: UUID?
    private var authStateContinuations: [UUID: AsyncStream<AuthState>.Continuation] = [:]

    // MARK: - Init

    /// Creates a session backed by an unconnected Socket.IO client.
    public init(client: any SocketClient) {
        self.client = client
    }

    deinit {
        statusObserverTask?.cancel()
        initObserverTask?.cancel()
        authFailedObserverTask?.cancel()
        for continuation in authStateContinuations.values { continuation.finish() }
    }

    // MARK: - Public API

    /// Connects to an Audiobookshelf server and authenticates with an opaque bearer credential.
    /// Access tokens work throughout the maintained range; API-key JWTs require 2.37.0+.
    /// Refresh tokens are not supported credentials.
    ///
    /// The server URL may include a RouterBasePath. Endpoint resolution is delegated to
    /// `RagnarSocketIO`. Repeating the URL lets the client preserve its active transport while a
    /// changed token is re-emitted for application authentication. A session is bound to its
    /// first server URL; use a fresh client and session for another server or account.
    ///
    /// Returning does not establish transport or application-authentication readiness. Observe
    /// ``authStateUpdates()`` and wait for ``AuthState/authenticated(connectionID:userID:username:)``
    /// before sending protected commands.
    public func connect(to serverURL: URL, token: String) async throws {
        guard !isInvalidated else { throw SocketIOError.invalidated }
        guard !requiresNewSession else { throw LifecycleError.requiresNewSession }
        await startObservationIfNeeded()
        guard !isInvalidated else { throw SocketIOError.invalidated }
        guard !requiresNewSession else { throw LifecycleError.requiresNewSession }
        try Task.checkCancellation()
        if let sessionServerURL, sessionServerURL != serverURL {
            throw LifecycleError.requiresNewSession
        }

        authenticationFailureMessage = nil
        let intentID = UUID()
        connectionIntentID = intentID
        credentialRevision &+= 1
        let revision = credentialRevision
        let previousServerURL = currentServerURL
        let previousSessionServerURL = sessionServerURL
        let previousToken = currentToken
        let tokenChanged = token != previousToken

        sessionServerURL = serverURL
        currentServerURL = serverURL
        currentToken = token

        do {
            try await client.connect(to: .server(serverURL))
        } catch {
            if connectionIntentID == intentID {
                currentServerURL = previousServerURL
                sessionServerURL = previousSessionServerURL
                if credentialRevision == revision { currentToken = previousToken }
            }
            throw error
        }

        guard connectionIntentID == intentID, credentialRevision == revision else { return }
        if serverURL == previousServerURL, tokenChanged, isConnected {
            try await authenticate()
        }
    }

    /// Updates the opaque bearer credential and retries authentication on an active connection.
    /// API-key JWTs require 2.37.0+; refresh tokens are unsupported.
    /// Updates during an outstanding authentication attempt are coalesced to the newest token.
    /// A reply for a superseded token never publishes authenticated readiness. Use a new session
    /// for a different account; a detected account change disconnects this session.
    public func updateToken(_ token: String) async throws {
        guard !isInvalidated else { throw SocketIOError.invalidated }
        guard !requiresNewSession else { throw LifecycleError.requiresNewSession }
        credentialRevision &+= 1
        currentToken = token
        guard isConnected else { return }
        try await authenticate()
    }

    /// Disconnects and resets authentication while preserving event subscriptions for later reuse.
    ///
    /// Clears the active URL and credential but retains the session's original server/account binding.
    /// Pending application events remain buffered; reconnecting provides no replay of missed events.
    public func disconnect() async {
        authenticationFailureMessage = nil
        connectionIntentID = nil
        credentialRevision &+= 1
        currentToken = nil
        currentServerURL = nil
        isConnected = false
        authenticatedTransportConnectionID = nil
        authenticationToken = nil
        authenticationAttemptID = nil
        await client.disconnect()
        setAuthState(.unauthenticated)
    }

    /// Permanently invalidates the session and finishes session-owned streams.
    ///
    /// Publishes ``AuthState/unauthenticated`` and finishes authentication observation. The client
    /// terminates event streams with `SocketIOError.invalidated`. Further use requires a new client and session.
    public func invalidate() async {
        guard !isInvalidated else { return }
        isInvalidated = true
        authenticationFailureMessage = nil
        connectionIntentID = nil
        credentialRevision &+= 1
        currentToken = nil
        currentServerURL = nil
        isConnected = false
        authenticatedTransportConnectionID = nil
        authenticationToken = nil
        authenticationAttemptID = nil
        setAuthState(.unauthenticated)

        statusObserverTask?.cancel()
        initObserverTask?.cancel()
        authFailedObserverTask?.cancel()
        statusObserverTask = nil
        initObserverTask = nil
        initObserverID = nil
        authFailedObserverTask = nil
        authFailedObserverID = nil

        for continuation in authStateContinuations.values {
            continuation.finish()
        }
        authStateContinuations.removeAll()
        await client.invalidate()
    }

    /// Returns a throwing typed stream using the event's declared delivery policy by default.
    ///
    /// An explicit `policy` overrides the event contract. Bounded delivery can drop occurrences;
    /// lossless delivery terminates on overflow or decoding failure. Subscriptions survive disconnects
    /// with their pending values, but the server does not replay events missed while disconnected.
    public func events<Event: SocketEvent>(
        for event: Event.Type,
        policy: SocketStreamPolicy? = nil
    ) async -> SocketEventStream<Event> {
        await client.events(for: event, policy: policy)
    }

    /// Emits a client-originated event with a payload.
    ///
    /// Wait for authenticated readiness before sending protected commands. This method delegates
    /// transport readiness to the client and rejects manual ``AuthEvent`` emission.
    public func emit<Event: EmittableSocketEvent>(
        _ event: Event.Type,
        _ payload: Event.Schema
    ) async throws {
        guard Event.name != AuthEvent.name else { throw LifecycleError.authenticationManagedBySession }
        try await client.emit(event, payload)
    }

    /// Emits a zero-argument client-originated event.
    ///
    /// Protected commands require authenticated readiness; manual ``AuthEvent`` emission is reserved
    /// for the session's credential lifecycle.
    public func emit<Event: EmittableSocketEvent>(
        _ event: Event.Type
    ) async throws where Event.Schema == SocketEmptyBody {
        guard Event.name != AuthEvent.name else { throw LifecycleError.authenticationManagedBySession }
        try await client.emit(event)
    }

    /// Returns transport status independently from Audiobookshelf authentication state.
    public func statusUpdates() async -> AsyncStream<SocketConnectionStatus> {
        await client.statusUpdates()
    }

    /// Returns the current authentication state and subsequent newest-state updates.
    ///
    /// The current state is emitted immediately and only the newest pending state is retained.
    /// This stream is not a lossless event log. Invalidation publishes unauthenticated state and
    /// finishes observation; calling after invalidation returns that final state and then finishes.
    public func authStateUpdates() -> AsyncStream<AuthState> {
        let subscriptionID = UUID()
        let (stream, continuation) = AsyncStream<AuthState>.makeStream(
            bufferingPolicy: .bufferingNewest(1)
        )
        continuation.yield(authState)

        guard !isInvalidated else {
            continuation.finish()
            return stream
        }

        authStateContinuations[subscriptionID] = continuation
        continuation.onTermination = { [weak self] _ in
            Task { await self?.removeAuthStateContinuation(subscriptionID) }
        }
        return stream
    }
}

// MARK: - Authentication Lifecycle

extension ABSSocketSession {
    func handleStatusChange(_ status: SocketConnectionStatus) async {
        switch status {
        case .connected:
            await handleConnected()

        case .disconnected, .connecting, .reconnecting, .failed:
            isConnected = false
            authenticatedTransportConnectionID = nil
            authenticationToken = nil
            authenticationAttemptID = nil
            if let authenticationFailureMessage {
                setAuthState(.failed(message: authenticationFailureMessage))
            } else {
                setAuthState(.unauthenticated)
            }

        case .invalidated:
            await invalidate()
        }
    }

    private func handleConnected() async {
        guard !requiresNewSession else {
            await client.disconnect()
            return
        }
        if transportConnectionID > 0 {
            // Authentication streams can retain replies from the previous transport.
            isConnected = false
            authenticationToken = nil
            authenticationAttemptID = nil
            initObserverTask?.cancel()
            authFailedObserverTask?.cancel()
            initObserverTask = nil
            authFailedObserverTask = nil
            initObserverID = nil
            authFailedObserverID = nil
            await startInitObservationIfNeeded()
            await startAuthFailedObservationIfNeeded()
        }
        guard !isInvalidated else { return }
        authenticationFailureMessage = nil
        isConnected = true
        transportConnectionID &+= 1
        authenticationToken = nil
        authenticationAttemptID = nil
        do {
            try await authenticate()
        } catch {
            setAuthState(.unauthenticated)
        }
    }

    private func authenticate() async throws {
        guard let currentToken, isConnected, !requiresNewSession else { return }
        guard authenticationAttemptID == nil else { return }
        let attemptID = UUID()
        authenticationAttemptID = attemptID
        authenticationToken = currentToken
        setAuthState(.authenticating)
        do {
            try await client.emit(AuthEvent.self, currentToken)
        } catch {
            if authenticationAttemptID == attemptID {
                // A failed asynchronous send may have reached the server. Retire the
                // uncertain transport; retain the newest desired token for an explicit reconnect.
                await disconnectUncertainAuthentication(message: error.localizedDescription)
            }
            throw error
        }
    }

    func handleInit(_ payload: InitEvent.Schema, observerID: UUID) async {
        guard initObserverID == observerID, isConnected, let completedToken = authenticationToken else { return }
        authenticationToken = nil
        authenticationAttemptID = nil

        if let sessionUserID, sessionUserID != payload.userId {
            requiresNewSession = true
            await disconnectUncertainAuthentication(message: "Account changes require a new socket session.")
            return
        }
        sessionUserID = payload.userId
        if sessionServerURL == nil { sessionServerURL = currentServerURL }
        guard completedToken == currentToken else {
            await authenticateQueuedToken()
            return
        }

        if authenticatedTransportConnectionID != transportConnectionID {
            authenticatedConnectionID &+= 1
            authenticatedTransportConnectionID = transportConnectionID
        }
        setAuthState(.authenticated(
            connectionID: authenticatedConnectionID,
            userID: payload.userId,
            username: payload.username
        ))
    }

    func handleAuthFailure(message: String, observerID: UUID) async {
        guard authFailedObserverID == observerID, isConnected, let completedToken = authenticationToken else { return }
        authenticationToken = nil
        authenticationAttemptID = nil
        guard completedToken == currentToken else {
            await authenticateQueuedToken()
            return
        }
        setAuthState(.failed(message: message))
    }

    private func authenticateQueuedToken() async {
        do {
            try await authenticate()
        } catch {
            setAuthState(.failed(message: error.localizedDescription))
        }
    }

    func disconnectUncertainAuthentication(message: String) async {
        authenticationFailureMessage = message
        connectionIntentID = nil
        credentialRevision &+= 1
        isConnected = false
        authenticationToken = nil
        authenticationAttemptID = nil
        authenticatedTransportConnectionID = nil
        await client.disconnect()
        setAuthState(.failed(message: message))
    }

    func setAuthState(_ state: AuthState) {
        guard authState != state else { return }
        authState = state
        for continuation in authStateContinuations.values {
            continuation.yield(state)
        }
    }

    private func removeAuthStateContinuation(_ subscriptionID: UUID) {
        authStateContinuations.removeValue(forKey: subscriptionID)
    }
}
