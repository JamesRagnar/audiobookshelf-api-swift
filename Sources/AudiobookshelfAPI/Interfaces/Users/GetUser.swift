import Foundation
import RagnarNetworking

/// Get user by ID.
public struct GetUser: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/users/{userId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve user.
        ///
        /// - Parameter userId: The ID of the user to retrieve.
        public init(userId: String) {
            self.path = "/api/users/\(userId)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetUser``.
    public typealias Response = User

    // MARK: - Errors

    /// Endpoint failures reported by ``GetUser``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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
