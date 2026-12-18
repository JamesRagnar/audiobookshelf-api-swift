import Foundation
import RagnarNetworking

/// Search for podcasts via iTunes.
public struct SearchExternalPodcasts: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/search/podcast`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/search/podcast"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to search external podcasts.
        ///
        /// - Parameters:
        ///   - term: The search term for podcast search.
        ///   - country: Storefront country. The server defaults to `us`.
        public init(term: String, country: String? = nil) {
            var items = [URLQueryItem(name: "term", value: term)]
            items.appendIfPresent("country", country)
            self.queryItems = items
        }
    }

    // MARK: - Response

    /// Null for an explicitly empty term on server 2.31.0 and later.
    public typealias Response = [ExternalPodcastSearchResult]?

    // MARK: - Errors

    /// Endpoint failures reported by ``SearchExternalPodcasts``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The server could not complete the operation (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
