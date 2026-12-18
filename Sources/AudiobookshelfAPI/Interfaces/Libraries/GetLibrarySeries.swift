import Foundation
import RagnarNetworking

/// This endpoint returns a library's series.
public struct GetLibrarySeries: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/series`.
    public struct Request: InterfaceRequest {
        /// Optional response enrichments requested through the `include` query parameter.
        public enum Include: String {
            case rssfeed
        }

        /// Server sort keys accepted by ``GetLibrarySeries``.
        public enum Sort: String, CaseIterable, Sendable {
            case numBooks

            case totalDuration

            case addedAt

            case name

            case lastBookAdded

            case lastBookUpdated

            case random
        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library series.
        /// - Parameters:
        ///   - libraryID: The ID of the library.
        ///   - limit: Results per page. Zero or omission applies no limit.
        ///   - page: The page number (0 indexed) to request.
        ///   - sort: What to sort the results by. By default, the results will be sorted by series name.
        ///   - descending: Whether to reverse the sort order.
        ///   - filter: Series filter; issues and feed-open are unavailable.
        ///   - include: A comma separated list of what to include with the library items.
        public init(
            libraryID: String,
            limit: Int? = nil,
            page: Int? = nil,
            sort: Sort? = nil,
            descending: Bool? = nil,
            filter: String? = nil,
            include: Set<Include>? = nil
        ) {
            self.path = "/api/libraries/\(libraryID)/series"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("limit", limit?.description)
            queryItems.appendIfPresent("page", page?.description)
            queryItems.appendIfPresent("sort", sort?.rawValue)
            queryItems.appendIfPresent("desc", descending?.binaryString)
            queryItems.appendIfPresent("filter", filter)
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// Series results with pagination and the applied query options.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The requested series.
        /// Nested books are always minified; the minified response field is only a query echo.
        /// If rssfeed was requested, an RSS Feed Minified object or null as rssFeed, the series' RSS feed if it has one
        /// open, will be added to the series.
        public let results: [Series]

        /// The total number of results.
        public let total: Int

        /// The limit set in the request.
        public let limit: Int

        /// The page set in request.
        public let page: Int

        /// The sort set in the request. Will not exist if no sort was set.
        public let sortBy: String?

        /// Whether to reverse the sort order.
        public let sortDesc: Bool

        /// The filter set in the request, URL decoded. Will not exist if no filter was set.
        public let filterBy: String?

        /// Whether minified was set in the request.
        public let minified: Bool

        /// The requested include.
        public let include: String
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibrarySeries``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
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
