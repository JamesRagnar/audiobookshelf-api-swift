import Foundation
import RagnarNetworking

/// This endpoint retrieves a collection.
public struct GetCollection: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/collections/{collectionID}`.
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

        /// Creates a request to retrieve collection.
        ///
        /// - Parameters:
        ///   - collectionID: The ID of the collection.
        ///   - include: Optional data to include with the collection.
        public init(
            collectionID: String,
            include: Set<Include>? = nil
        ) {
            self.path = "/api/collections/\(collectionID)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``GetCollection``.
    public typealias Response = Collection

    // MARK: - Errors

    /// Endpoint failures reported by ``GetCollection``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The collection is missing or inaccessible, or no books are visible to the caller (HTTP 404).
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
