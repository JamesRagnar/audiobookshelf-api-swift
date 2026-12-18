import Foundation
import RagnarNetworking

/// Upload an author image from a URL.
public struct UploadAuthorImage: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/authors/{authorId}/image`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to upload author image.
        ///
        /// - Parameters:
        ///   - authorId: The ID of the author.
        ///   - url: The URL of the image to upload.
        public init(
            authorId: String,
            url: String
        ) {
            self.path = "/api/authors/\(authorId)/image"
            self.body = Payload(url: url)
        }
    }

    // MARK: - Response

    /// The author record after uploading its image.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The author returned by the operation.
        public let author: Author
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UploadAuthorImage``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The server could not complete the operation (HTTP 500).
        case internalError

        /// No author exists with the given ID (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension UploadAuthorImage.Request {
    /// The JSON body encoded by ``UploadAuthorImage/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let url: String
    }
}
