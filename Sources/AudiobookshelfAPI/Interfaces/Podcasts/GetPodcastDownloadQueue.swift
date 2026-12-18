import Foundation
import RagnarNetworking

/// Get current download queue for a podcast.
public struct GetPodcastDownloadQueue: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/podcasts/{podcastId}/downloads`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve podcast download queue.
        ///
        /// - Parameter podcastId: The ID of the podcast library item.
        public init(podcastId: String) {
            self.path = "/api/podcasts/\(podcastId)/downloads"
        }
    }

    // MARK: - Response

    /// The podcast's pending and active download entries.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The queued downloads for this podcast. Does not include an in-progress download.
        public let downloads: [PodcastEpisodeDownload]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetPodcastDownloadQueue``.
    public enum AudiobookshelfError: Error, Sendable {
        /// You do not have access to this library item (HTTP 403).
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
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
