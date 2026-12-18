import Foundation
import RagnarNetworking

/// This endpoint returns a library's collections.
public struct GetLibraryCollections: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/collections`.
    public struct Request: InterfaceRequest {
        /// Optional response enrichments requested through the `include` query parameter.
        public enum Include: String {
            case rssfeed
        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library collection.
        ///
        /// - Parameters:
        ///   - libraryID: The ID of the library.
        ///   - limit: Limit the number of returned results per page. If 0, no limit will be applied.
        ///   - page: Zero-based page; ignored when no limit applies.
        ///   - minified: Whether to request minified objects.
        ///   - include: A comma separated list of what to include with the library items.
        public init(
            libraryID: String,
            limit: Int? = nil,
            page: Int? = nil,
            minified: Bool? = nil,
            include: Set<Include>? = nil
        ) {
            self.path = "/api/libraries/\(libraryID)/collections"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("limit", limit?.description)
            queryItems.appendIfPresent("page", page?.description)
            queryItems.appendIfPresent("minified", minified?.binaryString)
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// Collection results with the server's pagination and query metadata.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The requested collections.
        /// The server echoes minified but always returns expanded collection serialization.
        /// If rssfeed was requested, an RSS Feed Minified object or null as rssFeed, the collection's RSS feed if it
        /// has one open, will be added to the collections.
        public let results: [Collection]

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

    /// Endpoint failures reported by ``GetLibraryCollections``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
        case notFound

        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden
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
