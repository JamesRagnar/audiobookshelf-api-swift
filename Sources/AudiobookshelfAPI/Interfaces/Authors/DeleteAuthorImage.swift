import Foundation
import RagnarNetworking

/// Delete an author image.
public struct DeleteAuthorImage: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/authors/{authorId}/image`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete author image.
        ///
        /// - Parameters:
        ///   - authorId: The ID of the author.
        public init(authorId: String) {
            self.path = "/api/authors/\(authorId)/image"
        }
    }

    // MARK: - Response

    /// The author record after removing its image.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The author returned by the operation.
        public let author: Author
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteAuthorImage``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// No author exists with the given ID (HTTP 404).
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
