import Foundation
import RagnarNetworking

/// This endpoint retrieves an author.
public struct GetAuthor: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/authors/{authorID}`.
    public struct Request: InterfaceRequest {
        /// Optional response enrichments requested through the `include` query parameter.
        public enum Include: String {
            case items

            case series
        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve author.
        ///
        /// - Parameters:
        ///   - authorID: The ID of the author.
        ///   - include: A comma separated list of what to include with the author. The options are items and series.
        /// series will only have an effect if items are included.
        ///   - libraryID: Legacy query parameter. The server uses the author's library association to resolve items.
        public init(
            authorID: String,
            include: Set<Include>? = nil,
            libraryID: String? = nil
        ) {
            self.path = "/api/authors/\(authorID)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("include", include?.joined())
            queryItems.appendIfPresent("library", libraryID)
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``GetAuthor``.
    public typealias Response = Author

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAuthor``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The author does not exist or, on server 2.36.1+, belongs to an inaccessible library (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
