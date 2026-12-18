import Foundation
import RagnarNetworking

/// This endpoint deletes a specific persisted playback session.
/// On server 2.38.0+, a non-admin user cannot delete another user's session, even with delete permission.
/// Deleting another user's session requires admin/root access in addition to existing permission rules.
public struct DeleteSession: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/sessions/{sessionID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete session.
        ///
        /// - Parameter sessionID: The ID of the playback session to delete.
        public init(sessionID: String) {
            self.path = "/api/sessions/\(sessionID)"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteSession``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Session with the provided ID was not found (HTTP 404).
        case notFound

        /// Insufficient permissions or a session owned by another user (HTTP 403).
        case forbidden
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
