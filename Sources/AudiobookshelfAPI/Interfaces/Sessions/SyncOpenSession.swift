import Foundation
import RagnarNetworking

/// Syncs the position of an open listening session and returns the status text `OK`.
public struct SyncOpenSession: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/session/{sessionID}/sync`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to sync open session.
        ///
        /// - Parameters:
        ///   - sessionID: The ID of the listening session.
        ///   - currentTime: The current time (in seconds) of the playback position.
        ///   - timeListened: The amount of time (in seconds) the user has spent listening since the last session sync.
        ///   - duration: The total duration in seconds. Zero uses the duration already held by the server.
        public init(
            sessionID: String,
            currentTime: Float,
            timeListened: Float,
            duration: Float
        ) {
            self.path = "/api/session/\(sessionID)/sync"

            self.body = Payload(
                currentTime: currentTime,
                timeListened: timeListened,
                duration: duration
            )
        }
    }

    // MARK: - Response

    /// The raw UTF-8 response text returned by the server.
    public typealias Response = String

    // MARK: - Errors

    /// Endpoint failures reported by ``SyncOpenSession``.
    public enum AudiobookshelfError: Error, Sendable {
        /// User is not allowed to access another user's open session (HTTP 403).
        case forbidden

        /// No open session has this ID. Servers before 2.31.0 also use 404 for another user's session.
        case notFound

        /// There was an error syncing the session (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension SyncOpenSession.Request {
    /// The JSON body encoded by ``SyncOpenSession/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let currentTime: Float

        let timeListened: Float

        let duration: Float
    }
}
