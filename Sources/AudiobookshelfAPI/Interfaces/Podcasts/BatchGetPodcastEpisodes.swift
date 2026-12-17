import Foundation
import RagnarNetworking

/// Fetch expanded episodes on server 2.39.0+. Results retain request order; missing episodes
/// and non-podcast items are omitted. An inaccessible matched podcast rejects the whole request.
public struct BatchGetPodcastEpisodes: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/episodes/batch/get"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        public init(episodes: [PodcastEpisodeSelection]) {
            self.body = Payload(episodes: episodes)
        }

    }

    // MARK: Response

    public struct Response: Decodable, Sendable, InterfaceResponse {

        /// Expanded episodes, including their audio track, duration and size.
        public let episodes: [PodcastEpisode]

    }

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        case forbidden

        case internalServerError

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )

}

public extension BatchGetPodcastEpisodes.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let episodes: [PodcastEpisodeSelection]

    }

}
