import Foundation
import RagnarNetworking

/// This endpoint retrieves details of an active playback session.
public struct GetOpenSession: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/session/{sessionID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve open session.
        ///
        /// - Parameter sessionID: The ID of the open listening session to retrieve.
        public init(sessionID: String) {
            self.path = "/api/session/\(sessionID)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetOpenSession``.
    public typealias Response = PlaybackSession

    // MARK: - Errors

    /// Endpoint failures reported by ``GetOpenSession``.
    public enum AudiobookshelfError: Error, Sendable {
        /// User is not allowed to access another user's open session (HTTP 403).
        case forbidden

        /// No listening session with the provided ID is open, or the session belongs to another user (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
