import Foundation
import RagnarNetworking

/// This endpoint returns a specific series from a library, optionally including progress information.
public struct GetLibrarySeriesById: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryId}/series/{seriesId}`.
    public struct Request: InterfaceRequest {
        /// Optional response enrichments requested through the `include` query parameter.
        public enum Include: String {
            case progress

            case rssfeed
        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library series by ID.
        /// - Parameters:
        ///   - libraryId: The ID of the library.
        ///   - seriesId: The ID of the series to retrieve.
        ///   - include: What to include with the series (e.g., progress).
        public init(
            libraryId: String,
            seriesId: String,
            include: Set<Include>? = nil
        ) {
            self.path = "/api/libraries/\(libraryId)/series/\(seriesId)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``GetLibrarySeriesById``.
    public typealias Response = Series

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibrarySeriesById``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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
