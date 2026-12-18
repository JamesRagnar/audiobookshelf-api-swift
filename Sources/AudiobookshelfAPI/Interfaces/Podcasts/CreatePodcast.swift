import Foundation
import RagnarNetworking

/// Create a new podcast in a library.
public struct CreatePodcast: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to create podcast.
        ///
        /// - Parameters:
        ///   - libraryId: The ID of the library.
        ///   - folderId: The folder ID within the library.
        ///   - path: Full filesystem path for the podcast folder.
        ///   - metadata: Podcast metadata.
        ///   - tags: Optional media.tags string list; nil defaults to [], [] is explicit.
        ///   - autoDownloadEpisodes: Optional media.autoDownloadEpisodes; nil defaults false.
        ///   - autoDownloadSchedule: Optional media.autoDownloadSchedule cron string;
        ///     nil/empty uses the configured default (2.26.0+).
        /// Retention defaults are 0 kept / 3 new; change them using UpdateLibraryItemMedia.
        public init(
            libraryId: String,
            folderId: String,
            path: String,
            metadata: PodcastMetadataPayload,
            tags: [String]? = nil,
            autoDownloadEpisodes: Bool? = nil,
            autoDownloadSchedule: String? = nil
        ) {
            self.body = Payload(
                libraryId: libraryId,
                folderId: folderId,
                path: path,
                media: MediaPayload(metadata: metadata, tags: tags, autoDownloadEpisodes: autoDownloadEpisodes,
                                    autoDownloadSchedule: autoDownloadSchedule)
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``CreatePodcast``.
    public typealias Response = LibraryItem

    // MARK: - Errors

    /// Endpoint failures reported by ``CreatePodcast``.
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

extension CreatePodcast.Request {
    /// The JSON body encoded by ``CreatePodcast/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryId: String
        let folderId: String
        let path: String
        let media: MediaPayload
    }

    /// Podcast metadata nested within the creation request.
    public struct MediaPayload: Encodable, Sendable {
        let metadata: PodcastMetadataPayload
        let tags: [String]?
        let autoDownloadEpisodes: Bool?
        let autoDownloadSchedule: String?
    }

    /// The title, author and feed URL supplied when creating a podcast.
    public struct PodcastMetadataPayload: Encodable, Sendable {
        let title: String?
        let author: String?
        let description: String?
        let releaseDate: String?
        let genres: [String]?
        let feedUrl: String?
        let imageUrl: String?
        let itunesPageUrl: String?
        let itunesId: String?
        let itunesArtistId: String?
        let language: String?
        let explicit: Bool?
        let type: String?

        /// Creates the podcast title, author and feed metadata for the new library item.
        public init(
            title: String? = nil,
            author: String? = nil,
            description: String? = nil,
            releaseDate: String? = nil,
            genres: [String]? = nil,
            feedUrl: String? = nil,
            imageUrl: String? = nil,
            itunesPageUrl: String? = nil,
            itunesId: String? = nil,
            itunesArtistId: String? = nil,
            language: String? = nil,
            explicit: Bool? = nil,
            type: String? = nil
        ) {
            self.title = title
            self.author = author
            self.description = description
            self.releaseDate = releaseDate
            self.genres = genres
            self.feedUrl = feedUrl
            self.imageUrl = imageUrl
            self.itunesPageUrl = itunesPageUrl
            self.itunesId = itunesId
            self.itunesArtistId = itunesArtistId
            self.language = language
            self.explicit = explicit
            self.type = type
        }
    }
}
