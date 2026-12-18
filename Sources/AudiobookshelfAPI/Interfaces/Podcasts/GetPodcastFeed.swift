import Foundation
import RagnarNetworking

/// Fetch and parse a podcast's RSS feed.
///
/// This does not create anything. It returns the parsed feed so a client can preview it before
/// calling `CreatePodcast`.
public struct GetPodcastFeed: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/feed`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/feed"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Looks up parsed RSS only, with exactly the required wire rssFeed (2.26.0+).
        public init(rssFeed: String) {
            self.body = Payload(rssFeed: rssFeed, libraryId: nil, folderId: nil, autoDownloadEpisodes: nil)
        }

        /// Legacy feed lookup on 2.26.0+; this endpoint creates nothing.
        /// - Parameters:
        ///   - rssFeed: Required wire RSS URL.
        ///   - libraryId: Legacy field, transmitted but ignored.
        ///   - folderId: Legacy field, transmitted but ignored.
        ///   - autoDownloadEpisodes: Legacy field, non-nil values transmitted but ignored.
        @available(*, deprecated, message: "Use init(rssFeed:); the other fields are ignored.")
        public init(
            rssFeed: String,
            libraryId: String,
            folderId: String,
            autoDownloadEpisodes: Bool? = nil
        ) {
            self.body = Payload(
                rssFeed: rssFeed,
                libraryId: libraryId,
                folderId: folderId,
                autoDownloadEpisodes: autoDownloadEpisodes
            )
        }
    }

    // MARK: - Response

    /// The parsed podcast metadata and feed episodes.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The parsed RSS feed.
        public let podcast: PodcastFeed
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetPodcastFeed``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension GetPodcastFeed.Request {
    /// The JSON body encoded by ``GetPodcastFeed/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let rssFeed: String
        let libraryId: String?
        let folderId: String?
        let autoDownloadEpisodes: Bool?
    }
}

/// The previous name for ``GetPodcastFeed``, which described the endpoint incorrectly.
@available(*, deprecated, renamed: "GetPodcastFeed")
public typealias CreatePodcastFromFeed = GetPodcastFeed
