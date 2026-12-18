import Foundation
import RagnarNetworking

/// Fetch expanded episodes on server 2.39.0+. Results retain request order; missing episodes
/// and non-podcast items are omitted. An inaccessible matched podcast rejects the whole request.
public struct BatchGetPodcastEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/episodes/batch/get`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/episodes/batch/get"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/podcasts/episodes/batch/get`.
        public init(episodes: [PodcastEpisodeSelection]) {
            self.body = Payload(episodes: episodes)
        }
    }

    // MARK: - Response

    /// The episodes matched by the batch selection.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Expanded episodes, including their audio track, duration and size.
        public let episodes: [PodcastEpisode]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchGetPodcastEpisodes``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The server could not complete the operation (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension BatchGetPodcastEpisodes.Request {
    /// The JSON body encoded by ``BatchGetPodcastEpisodes/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let episodes: [PodcastEpisodeSelection]
    }
}
