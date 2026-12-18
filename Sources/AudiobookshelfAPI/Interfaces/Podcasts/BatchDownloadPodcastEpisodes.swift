import Foundation
import RagnarNetworking

/// Download selected episode files as a ZIP attachment on server 2.39.0+. Requires download permission.
/// Missing episodes are skipped; no downloadable files return 404. Matched podcasts determine folder
/// grouping, and duplicate archive names are disambiguated. Stream errors after headers may truncate data.
public struct BatchDownloadPodcastEpisodes: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/episodes/batch/download`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/episodes/batch/download"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/podcasts/episodes/batch/download`.
        public init(episodes: [PodcastEpisodeSelection]) {
            self.body = Payload(episodes: episodes)
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchDownloadPodcastEpisodes``.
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

extension BatchDownloadPodcastEpisodes.Request {
    /// The JSON body encoded by ``BatchDownloadPodcastEpisodes/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let episodes: [PodcastEpisodeSelection]
    }
}
