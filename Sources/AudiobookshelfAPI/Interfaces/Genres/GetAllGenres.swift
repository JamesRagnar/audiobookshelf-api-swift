import Foundation
import RagnarNetworking

/// Get all genres from library items.
public struct GetAllGenres: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/genres`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/genres"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/genres`.
        public init() {}
    }

    // MARK: - Response

    /// The genre names known to the server.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The genre names returned by the server.
        public let genres: [String]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAllGenres``.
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
