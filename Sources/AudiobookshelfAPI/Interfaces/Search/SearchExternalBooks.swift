import Foundation
import RagnarNetworking

/// Search for books via external providers.
public struct SearchExternalBooks: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/search/books`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/search/books"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to search external books.
        ///
        /// - Parameters:
        ///   - title: The book title to search for.
        ///   - author: The author name to search for.
        ///   - provider: Built-in or custom search provider. The server defaults to `google`.
        ///   - libraryItemID: Optional item used for metadata matching and ranking.
        public init(
            title: String? = nil,
            author: String? = nil,
            provider: String? = nil,
            libraryItemID: String? = nil
        ) {
            var items: [URLQueryItem] = []
            items.appendIfPresent("title", title)
            items.appendIfPresent("author", author)
            items.appendIfPresent("provider", provider)
            items.appendIfPresent("id", libraryItemID)
            self.queryItems = items.isEmpty ? nil : items
        }
    }

    // MARK: - Response

    /// The result returned by ``SearchExternalBooks``.
    public typealias Response = [ExternalBookSearchResult]

    // MARK: - Errors

    /// Endpoint failures reported by ``SearchExternalBooks``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// Item lookup failed. This response is explicit starting with server 2.31.0 (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalServerError
    }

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
