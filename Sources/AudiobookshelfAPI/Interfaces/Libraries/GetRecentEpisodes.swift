import Foundation
import RagnarNetworking

/// This endpoint returns the most recent podcast episodes in a library.
public struct GetRecentEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryId}/recent-episodes`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve recent episodes.
        /// - Parameters:
        ///   - libraryId: The ID of the library.
        ///   - limit: The maximum number of episodes to return.
        ///   - page: The page number (0 indexed) to request.
        public init(
            libraryId: String,
            limit: Int? = nil,
            page: Int? = nil
        ) {
            self.path = "/api/libraries/\(libraryId)/recent-episodes"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("limit", limit?.description)
            queryItems.appendIfPresent("page", page?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// Recent episodes with the applied page and limit, without a total count.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The recent podcast episodes.
        public let episodes: [PodcastEpisode]

        /// The limit set in the request.
        public let limit: Int

        /// The page set in the request.
        public let page: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetRecentEpisodes``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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
