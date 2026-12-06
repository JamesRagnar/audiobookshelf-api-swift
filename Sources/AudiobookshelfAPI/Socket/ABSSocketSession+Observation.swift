import Foundation
import RagnarSocketIO

// MARK: - Authentication Observation

extension ABSSocketSession {

    private struct AuthFailedEvent: SocketEvent {
        static let name = "auth_failed"

        struct Schema: Decodable, Sendable {
            let message: String
        }
    }

    func startObservationIfNeeded() async {
        guard !isInvalidated else { return }

        if statusObserverTask == nil {
            let statusStream = await client.statusUpdates()
            guard !isInvalidated, statusObserverTask == nil else { return }
            statusObserverTask = observeStatus(statusStream)
        }

        await startInitObservationIfNeeded()
        await startAuthFailedObservationIfNeeded()
    }

    func startInitObservationIfNeeded() async {
        guard initObserverID == nil, !isInvalidated else { return }
        let observerID = UUID()
        initObserverID = observerID
        let stream = await client.events(for: InitEvent.self, policy: .lossless)
        guard initObserverID == observerID, !isInvalidated else { return }
        initObserverTask = observeInit(stream, observerID: observerID)
    }

    func startAuthFailedObservationIfNeeded() async {
        guard authFailedObserverID == nil, !isInvalidated else { return }
        let observerID = UUID()
        authFailedObserverID = observerID
        let stream = await client.events(for: AuthFailedEvent.self, policy: .lossless)
        guard authFailedObserverID == observerID, !isInvalidated else { return }
        authFailedObserverTask = observeAuthFailure(stream, observerID: observerID)
    }

    private func observeStatus(
        _ stream: AsyncStream<SocketConnectionStatus>
    ) -> Task<Void, Never> {
        Task { [weak self] in
            for await status in stream {
                guard !Task.isCancelled else { return }
                await self?.handleStatusChange(status)
            }
        }
    }

    private func observeInit(
        _ stream: SocketEventStream<InitEvent>,
        observerID: UUID
    ) -> Task<Void, Never> {
        Task { [weak self] in
            do {
                for try await payload in stream {
                    guard !Task.isCancelled else { return }
                    await self?.handleInit(payload, observerID: observerID)
                }
            } catch {
                guard !Task.isCancelled else { return }
                await self?.initObservationTerminated(observerID, error: error)
                return
            }
            guard !Task.isCancelled else { return }
            await self?.initObservationTerminated(observerID, error: nil)
        }
    }

    private func observeAuthFailure(
        _ stream: SocketEventStream<AuthFailedEvent>,
        observerID: UUID
    ) -> Task<Void, Never> {
        Task { [weak self] in
            do {
                for try await payload in stream {
                    guard !Task.isCancelled else { return }
                    await self?.handleAuthFailure(message: payload.message, observerID: observerID)
                }
            } catch {
                guard !Task.isCancelled else { return }
                await self?.authFailedObservationTerminated(observerID, error: error)
                return
            }
            guard !Task.isCancelled else { return }
            await self?.authFailedObservationTerminated(observerID, error: nil)
        }
    }

    private func initObservationTerminated(
        _ observerID: UUID,
        error: (any Error)?
    ) async {
        guard initObserverID == observerID else { return }
        initObserverTask = nil
        initObserverID = nil
        guard shouldReplaceAuthenticationObservation(after: error) else { return }
        if let error {
            // Lost replies cannot be correlated with a later attempt on this transport.
            await disconnectUncertainAuthentication(message: error.localizedDescription)
        }
        await startInitObservationIfNeeded()
    }

    private func authFailedObservationTerminated(
        _ observerID: UUID,
        error: (any Error)?
    ) async {
        guard authFailedObserverID == observerID else { return }
        authFailedObserverTask = nil
        authFailedObserverID = nil
        guard shouldReplaceAuthenticationObservation(after: error) else { return }
        if let error {
            // Lost replies cannot be correlated with a later attempt on this transport.
            await disconnectUncertainAuthentication(message: error.localizedDescription)
        }
        await startAuthFailedObservationIfNeeded()
    }

    private func shouldReplaceAuthenticationObservation(
        after error: (any Error)?
    ) -> Bool {
        guard !isInvalidated, let error else { return false }
        return error as? SocketIOError != .invalidated
    }

}
