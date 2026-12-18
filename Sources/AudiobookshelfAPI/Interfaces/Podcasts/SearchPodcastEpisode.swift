import Foundation
import RagnarNetworking

/// Search for a podcast episode by title.
public struct SearchPodcastEpisode: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/podcasts/{podcastId}/search-episode`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to search podcast episode.
        ///
        /// - Parameters:
        ///   - podcastId: The ID of the podcast library item.
        ///   - title: The episode title to search for.
        public init(podcastId: String, title: String) {
            self.path = "/api/podcasts/\(podcastId)/search-episode"
            self.queryItems = [URLQueryItem(name: "title", value: title)]
        }
    }

    // MARK: - Response

    /// Feed episodes matching the requested search.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Ranked matches on 2.26.0+; each contains its parsed RSS episode. Empty when none match.
        public let episodes: [Match]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``SearchPodcastEpisode``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// You do not have access to this library item, or you lack the required permission (HTTP 403).
        case forbidden

        /// The library item exists but is not a podcast (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension SearchPodcastEpisode {
    /// A feed episode matching the requested episode search.
    public struct Match: Decodable, Sendable {
        /// The parsed feed episode that matched the search.
        public let episode: PodcastFeedEpisode
    }
}
