import Foundation
import RagnarNetworking

/// Get a single series by ID.
/// The server deprecates this route in favor of a library-scoped series lookup.
public struct GetSeriesById: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/series/{seriesID}`.
    public struct Request: InterfaceRequest {
        /// Optional response enrichments requested through the `include` query parameter.
        public enum Include: String {
            case progress

            case rssFeed = "rssfeed"
        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve series by ID.
        ///
        /// - Parameters:
        ///   - seriesID: The ID of the series.
        ///   - include: Optional includes (progress, rssfeed).
        public init(
            seriesID: String,
            include: Set<Include>? = nil
        ) {
            path = "/api/series/\(seriesID)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``GetSeriesById``.
    public typealias Response = Series

    // MARK: - Errors

    /// Endpoint failures reported by ``GetSeriesById``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The series does not exist or contains no books accessible to the caller (HTTP 404).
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
