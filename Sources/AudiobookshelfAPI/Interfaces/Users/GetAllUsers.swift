import Foundation
import RagnarNetworking

/// List all users.
public struct GetAllUsers: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/users`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/users"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Optional includeLatestSession query convenience on 2.26.0+.
        /// True sends include=latestSession; false omits the query.
        public init(includeLatestSession: Bool = false) {
            self.queryItems = includeLatestSession ? [URLQueryItem(name: "include", value: "latestSession")] : nil
        }
    }

    // MARK: - Response

    /// The user accounts visible to the administrator.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// All users on the server.
        public let users: [User]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAllUsers``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}
