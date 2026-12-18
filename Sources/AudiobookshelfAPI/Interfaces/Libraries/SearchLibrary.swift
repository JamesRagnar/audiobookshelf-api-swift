import Foundation
import RagnarNetworking

/// This endpoint searches a library for the query and returns the results.
public struct SearchLibrary: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/search`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to search library.
        ///
        /// - Parameters:
        ///   - libraryID: The ID of the library.
        ///   - query: The search query, automatically URL Encoded
        ///   - limit: Limit the number of returned results.
        public init(
            libraryID: String,
            query: String,
            limit: Int? = nil
        ) {
            self.path = "/api/libraries/\(libraryID)/search"

            var queryItems: [URLQueryItem] = [URLQueryItem(name: "q", value: query)]
            queryItems.appendIfPresent("limit", limit?.description)
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// Library search matches grouped by media and metadata category.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The item results of the search. This attribute will be book or podcast depending on the library's media
        /// type.
        public let book: [LibraryItemSearchResult]?

        /// The item results of the search. This attribute will be book or podcast depending on the library's media
        /// type.
        public let podcast: [LibraryItemSearchResult]?

        /// The tag results of the search.
        public let tags: [TagSearchResult]?

        /// The series results of the search.
        public let series: [SeriesSearchResult]?

        /// The author results of the search.
        public let authors: [Author]?

        /// Genre matches for either library media type.
        public let genres: [TagSearchResult]?

        /// Narrator matches for book libraries.
        public let narrators: [NarratorSearchResult]?

        /// Podcast episode matches, with the matched episode under libraryItem.recentEpisode.
        public let episodes: [LibraryItemSearchResult]?
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``SearchLibrary``.
    public enum AudiobookshelfError: Error, Sendable {
        /// No query string (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden

        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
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

extension SearchLibrary.Response {
    /// A matching library item and its matched metadata text.
    public struct LibraryItemSearchResult: Decodable, Sendable {
        /// The matched library item.
        public let libraryItem: LibraryItem

        /// What the library item was matched on.
        public let matchKey: String?

        /// The text in the library item that the query matched to.
        public let matchText: String?
    }

    /// A matching series and its associated books.
    public struct SeriesSearchResult: Decodable, Sendable {
        /// The associated book series.
        public let series: Series

        /// The matching library items associated with the series.
        public let books: [LibraryItem]
    }

    /// A matching narrator and associated book count.
    public struct NarratorSearchResult: Decodable, Sendable {
        /// The matching narrator name.
        public let name: String

        /// The number of associated books.
        public let numBooks: Int
    }

    /// A matching tag and associated item count.
    public struct TagSearchResult: Decodable, Sendable {
        /// The tag value (e.g., "Science Fiction")
        public let name: String

        /// Number of items with this tag
        public let numItems: Int
    }
}
