import Foundation
import RagnarNetworking

/// Delete a user.
public struct DeleteUser: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/users/{userId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete user.
        ///
        /// - Parameter userId: The ID of the user to delete.
        public init(userId: String) {
            self.path = "/api/users/\(userId)"
        }
    }

    // MARK: - Response

    /// The user-deletion acknowledgement.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports success for the operation.
        public let success: Bool
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteUser``.
    public enum AudiobookshelfError: Error, Sendable {
        /// You cannot delete your own user (HTTP 400).
        case badRequest

        /// The target is the root user, which cannot be deleted (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
