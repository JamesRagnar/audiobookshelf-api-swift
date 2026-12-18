import Foundation
import RagnarNetworking

/// Delete selected episodes on server 2.39.0+. Missing episodes are skipped; no matches return 404.
/// Requires delete permission. One access-filtered `item_updated` event is emitted per changed podcast.
/// The count confirms database removal; hard-delete file failures are logged by the server.
public struct BatchDeletePodcastEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/episodes/batch/delete`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/episodes/batch/delete"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// `hard` also removes audio files from disk when true; nil omits the query key.
        public init(episodes: [PodcastEpisodeSelection], hard: Bool? = nil) {
            self.queryItems = hard.map { [URLQueryItem(name: "hard", value: $0 ? "1" : "0")] }
            self.body = Payload(episodes: episodes)
        }
    }

    // MARK: - Response

    /// The batch-delete acknowledgement and number of removed episodes.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports success for the operation.
        public let success: Bool

        /// Number of matched episodes removed, not the number requested.
        public let removed: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchDeletePodcastEpisodes``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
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

extension BatchDeletePodcastEpisodes.Request {
    /// The JSON body encoded by ``BatchDeletePodcastEpisodes/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let episodes: [PodcastEpisodeSelection]
    }
}
