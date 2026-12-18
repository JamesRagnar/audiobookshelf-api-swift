import Foundation
import RagnarNetworking

/// Match and update podcast episode metadata.
public struct MatchPodcastEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/{podcastId}/match-episodes`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to match podcast episodes.
        ///
        /// - Parameters:
        ///   - podcastId: The ID of the podcast library item.
        ///   - overrideDetails: Replace existing episode details when true.
        public init(podcastId: String, overrideDetails: Bool = false) {
            self.path = "/api/podcasts/\(podcastId)/match-episodes"
            self.queryItems = overrideDetails ? [URLQueryItem(name: "override", value: "1")] : nil
        }
    }

    // MARK: - Response

    /// The number of episodes changed by matching.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The number of episodes changed by matching.
        public let numEpisodesUpdated: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``MatchPodcastEpisodes``.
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
