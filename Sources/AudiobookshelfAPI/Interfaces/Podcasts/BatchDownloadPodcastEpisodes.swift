import Foundation
import RagnarNetworking

/// Download selected episode files as a ZIP attachment on server 2.39.0+. Requires download permission.
/// Missing episodes are skipped; no downloadable files return 404. Matched podcasts determine folder
/// grouping, and duplicate archive names are disambiguated. Stream errors after headers may truncate data.
public struct BatchDownloadPodcastEpisodes: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/episodes/batch/download"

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

    public typealias Response = Data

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

public extension BatchDownloadPodcastEpisodes.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let episodes: [PodcastEpisodeSelection]

    }

}
