import Foundation
import RagnarNetworking

/// Get all tags from library items.
public struct GetAllTags: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/tags`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/tags"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/tags`.
        public init() {}
    }

    // MARK: - Response

    /// The tag names known to the server.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The media tags.
        public let tags: [String]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAllTags``.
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
