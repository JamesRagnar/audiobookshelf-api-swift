import Foundation
import RagnarNetworking

/// Checks RSS and queues new episode downloads on 2.26.0+; this GET mutates state.
public struct CheckNewPodcastEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/podcasts/{podcastId}/checknew`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to check new podcast episodes.
        ///
        /// - Parameters:
        ///   - podcastId: Required podcast library-item ID.
        ///   - limit: Optional wire query limit; nil uses 3. Positive values limit downloads;
        ///     zero (normal no-limit choice) and negative values mean no limit.
        public init(podcastId: String, limit: Int? = nil) {
            self.path = "/api/podcasts/\(podcastId)/checknew"
            self.queryItems = limit.map { [URLQueryItem(name: "limit", value: String($0))] }
        }
    }

    // MARK: - Response

    /// The episodes returned by checking the podcast feed.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The new episodes found in the RSS feed.
        public let episodes: [PodcastFeedEpisode]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``CheckNewPodcastEpisodes``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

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

extension CheckNewPodcastEpisodes {
    /// Legacy RSS response name; now exposes the complete parsed episode.
    @available(*, deprecated, renamed: "PodcastFeedEpisode")
    public typealias RssPodcastEpisode = PodcastFeedEpisode
}
