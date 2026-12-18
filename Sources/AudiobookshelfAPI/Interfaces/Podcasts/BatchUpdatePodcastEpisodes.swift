import Foundation
import RagnarNetworking

/// Update selected episode metadata on server 2.39.0+. Requires update permission.
/// Missing episodes are skipped; no matches return 404. Recognized changes are saved in a database
/// transaction. One access-filtered `item_updated` event is emitted per changed podcast.
public struct BatchUpdatePodcastEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/episodes/batch/update`.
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

    // MARK: - Response

    /// The batch-update acknowledgement and number of changed episodes.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports success for the operation.
        public let success: Bool

        /// Number of episodes with actual changes, not the number requested or matched.
        public let updates: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchUpdatePodcastEpisodes``.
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

extension BatchUpdatePodcastEpisodes.Request {
    /// A podcast episode selection paired with a partial update.
    public struct Update: Encodable, Sendable {
        /// The podcast library-item identifier.
        public let libraryItemId: String

        /// The podcast episode identifier.
        public let episodeId: String

        /// The partial episode update to apply to this selection.
        public let payload: UpdatePodcastEpisode.Request.Payload

        /// Pairs an episode selection with the partial update to encode for it.
        public init(libraryItemId: String, episodeId: String, payload: UpdatePodcastEpisode.Request.Payload) {
            self.libraryItemId = libraryItemId
            self.episodeId = episodeId
            self.payload = payload
        }
    }

    /// The JSON body encoded by ``BatchUpdatePodcastEpisodes/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let updates: [Update]

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(updates)
        }
    }
}
