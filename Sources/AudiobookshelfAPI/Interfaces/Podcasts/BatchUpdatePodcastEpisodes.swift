import Foundation
import RagnarNetworking

/// Update selected episode metadata on server 2.39.0+. Requires update permission.
/// Missing episodes are skipped; no matches return 404. Recognized changes are saved in a database
/// transaction. One access-filtered `item_updated` event is emitted per changed podcast.
public struct BatchUpdatePodcastEpisodes: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/episodes/batch/update"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Entries must be nonempty with unique library-item and episode pairs.
        public init(updates: [Update]) {
            self.body = Payload(updates: updates)
        }

    }

    // MARK: Response

    public struct Response: Decodable, Sendable, InterfaceResponse {

        public let success: Bool

        /// Number of episodes with actual changes, not the number requested or matched.
        public let updates: Int

    }

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        case forbidden

        case notFound

        case internalServerError

    }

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

public extension BatchUpdatePodcastEpisodes.Request {

    struct Update: Encodable, Sendable {

        public let libraryItemId: String

        public let episodeId: String

        public let payload: UpdatePodcastEpisode.Request.Payload

        public init(libraryItemId: String, episodeId: String, payload: UpdatePodcastEpisode.Request.Payload) {
            self.libraryItemId = libraryItemId
            self.episodeId = episodeId
            self.payload = payload
        }

    }

    struct Payload: RequestBody, Encodable, Sendable {

        let updates: [Update]

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(updates)
        }

    }

}
