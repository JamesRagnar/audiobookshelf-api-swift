import Foundation
import RagnarNetworking

/// This endpoint retrieves an author's image.
/// Normal whole-image requests return bytes on 200. Conditional or range headers supplied
/// through a custom transport/configuration can produce 304 or 206; these surface through
/// generic response status handling rather than being interpreted as a complete image.
public struct GetAuthorImage: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/authors/{authorID}/image`.
    public struct Request: InterfaceRequest {
        /// Image formats shared with other scaled artwork requests.
        public typealias Format = ArtworkFormat

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to retrieve author image.
        ///
        /// - Parameters:
        ///   - authorID: The ID of the author.
        ///   - options: Scaling and cache-busting options for the requested image.
        public init(
            authorID: String,
            options: ArtworkRequestOptions = .init()
        ) {
            self.path = "/api/authors/\(authorID)/image"
            self.queryItems = options.queryItems
        }

        /// Creates a request to retrieve author image.
        ///
        /// - Parameters:
        ///   - authorID: The ID of the author.
        ///   - width: The requested width of the image.
        ///   - height: The requested height of the image. If null the image is scaled proportionately.
        ///   - format: The requested format of the image. The default value depends on the request headers.
        ///   - raw: Whether to get the raw author image file instead of a scaled version.
        ///   - timestamp: Cache-busting timestamp (typically the author's updatedAt value).
        public init(
            authorID: String,
            width: Int? = nil,
            height: Int? = nil,
            format: ArtworkFormat? = nil,
            raw: Bool? = nil,
            timestamp: Int? = nil
        ) {
            self.init(
                authorID: authorID,
                options: ArtworkRequestOptions(
                    width: width,
                    height: height,
                    format: format,
                    timestamp: timestamp,
                    raw: raw
                )
            )
        }
    }

    // MARK: - Response

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAuthorImage``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// No author with provided ID exists, or the author does not have an image (HTTP 404).
        case notFound

        /// There was an error when attempting to read the image file (HTTP 500).
        case internalServerError
    }

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
