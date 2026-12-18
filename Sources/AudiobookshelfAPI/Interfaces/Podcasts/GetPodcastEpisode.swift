import Foundation
import RagnarNetworking

/// This endpoint retrieves a podcast episode.
public struct GetPodcastEpisode: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/podcasts/{libraryItemID}/episode/{episodeID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/podcasts/{libraryItemID}/episode/{episodeID}`.
        public init(
            libraryItemID: String,
            episodeID: String
        ) {
            self.path = "/api/podcasts/\(libraryItemID)/episode/\(episodeID)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetPodcastEpisode``.
    public typealias Response = PodcastEpisode

    // MARK: - Errors

    /// Endpoint failures reported by ``GetPodcastEpisode``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The user is not allowed to access the library item (HTTP 403).
        case forbidden

        /// No podcast episode with the given ID exists (HTTP 404).
        case notFound

        /// The library item is not a podcast (HTTP 500).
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
