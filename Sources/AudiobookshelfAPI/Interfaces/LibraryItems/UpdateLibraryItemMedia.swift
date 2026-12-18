import Foundation
import RagnarNetworking

/// Update library item media metadata.
public struct UpdateLibraryItemMedia: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/items/{itemId}/media`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = LibraryItemMediaPayload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update library item media.
        ///
        /// - Parameters:
        ///   - itemId: The ID of the library item.
        ///   - mediaPayload: Media payload to update (metadata, tags, podcast settings, etc).
        public init(
            itemId: String,
            mediaPayload: LibraryItemMediaPayload
        ) {
            self.path = "/api/items/\(itemId)/media"
            self.body = mediaPayload
        }
    }

    // MARK: - Response

    /// The updated item with both raw and normalized change indicators.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Convenience value: true for Boolean true or a nonempty cover URL.
        /// Missing, null, false and an empty string are false. See rawUpdated for the wire value.
        public let updated: Bool

        /// Exact wire value. Nil means omitted; `.null` preserves an explicit JSON null.
        public let rawUpdated: JSONValue?

        /// The library item returned by the operation.
        public let libraryItem: LibraryItem

        private enum CodingKeys: String, CodingKey {
            case updated
            case libraryItem
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            rawUpdated = container.contains(.updated)
                ? try container.decode(JSONValue.self, forKey: .updated)
                : nil
            if !container.contains(.updated) {
                updated = false
            } else if try container.decodeNil(forKey: .updated) {
                updated = false
            } else if let value = try? container.decode(Bool.self, forKey: .updated) {
                updated = value
            } else {
                updated = !(try container.decode(String.self, forKey: .updated)).isEmpty
            }
            libraryItem = try container.decode(LibraryItem.self, forKey: .libraryItem)
        }
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateLibraryItemMedia``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The server could not complete the operation (HTTP 500).
        case internalError

        /// You do not have access to this library item, or you lack the required permission (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension UpdateLibraryItemMedia.Request {
    /// A partial media update for book metadata, tags or podcast download settings.
    ///
    /// Nil properties are omitted; explicit false, zero and empty arrays are transmitted.
    public struct LibraryItemMediaPayload: RequestBody, Encodable, Sendable {
        /// The book or podcast metadata fields to update.
        public let metadata: LibraryItemMediaMetadata?

        /// The media tags.
        public let tags: [String]?

        /// Whether to download new podcast episodes automatically.
        public let autoDownloadEpisodes: Bool?

        /// The cron expression controlling automatic podcast episode checks.
        public let autoDownloadSchedule: String?

        /// The last podcast episode-check timestamp, in milliseconds since the POSIX epoch.
        public let lastEpisodeCheck: Int?

        /// The maximum number of downloaded podcast episodes to retain.
        public let maxEpisodesToKeep: Int?

        /// The maximum number of new podcast episodes to download per check.
        public let maxNewEpisodesToDownload: Int?

        /// The podcast feed URL.
        public let url: String?

        /// Creates a partial media update, omitting fields whose values are nil.
        public init(
            metadata: LibraryItemMediaMetadata? = nil,
            tags: [String]? = nil,
            autoDownloadEpisodes: Bool? = nil,
            autoDownloadSchedule: String? = nil,
            lastEpisodeCheck: Int? = nil,
            maxEpisodesToKeep: Int? = nil,
            maxNewEpisodesToDownload: Int? = nil,
            url: String? = nil
        ) {
            self.metadata = metadata
            self.tags = tags
            self.autoDownloadEpisodes = autoDownloadEpisodes
            self.autoDownloadSchedule = autoDownloadSchedule
            self.lastEpisodeCheck = lastEpisodeCheck
            self.maxEpisodesToKeep = maxEpisodesToKeep
            self.maxNewEpisodesToDownload = maxNewEpisodesToDownload
            self.url = url
        }
    }

    /// Book or podcast metadata to update.
    ///
    /// Nil properties are omitted. Empty metadata strings can clear nullable strings;
    /// media-specific fields apply to the corresponding book or podcast.
    public struct LibraryItemMediaMetadata: Encodable, Sendable {
        /// The media title.
        public let title: String?

        /// The book subtitle.
        public let subtitle: String?

        /// The associated authors.
        public let authors: [LibraryItemMediaAuthorPayload]?

        /// The narrator names associated with the books.
        public let narrators: [String]?

        /// The associated book series.
        public let series: [LibraryItemMediaSeriesPayload]?

        /// The genre names to associate with the media.
        public let genres: [String]?

        /// The book publication year as supplied to the server.
        public let publishedYear: String?

        /// The book publication date as a server-defined string.
        public let publishedDate: String?

        /// The book publisher.
        public let publisher: String?

        /// The media description.
        public let description: String?

        /// The book ISBN.
        public let isbn: String?

        /// The Audible identifier.
        public let asin: String?

        /// The metadata language.
        public let language: String?

        /// Whether the media is marked as explicit.
        public let explicit: Bool?

        /// Whether the book is abridged.
        public let abridged: Bool?

        /// The podcast author or publisher name.
        public let author: String?

        /// The podcast release date as a server-defined string.
        public let releaseDate: String?

        /// The podcast RSS feed URL.
        public let feedUrl: String?

        /// The podcast artwork URL.
        public let imageUrl: String?

        /// The podcast page URL on Apple Podcasts.
        public let itunesPageUrl: String?

        /// The podcast identifier on Apple Podcasts.
        public let itunesId: String?

        /// The publisher identifier on Apple Podcasts.
        public let itunesArtistId: String?

        /// The podcast type supplied in its metadata.
        public let type: String?

        /// Creates a metadata update, omitting fields whose values are nil.
        public init(
            title: String? = nil,
            subtitle: String? = nil,
            authors: [LibraryItemMediaAuthorPayload]? = nil,
            narrators: [String]? = nil,
            series: [LibraryItemMediaSeriesPayload]? = nil,
            genres: [String]? = nil,
            publishedYear: String? = nil,
            publishedDate: String? = nil,
            publisher: String? = nil,
            description: String? = nil,
            isbn: String? = nil,
            asin: String? = nil,
            language: String? = nil,
            explicit: Bool? = nil,
            abridged: Bool? = nil,
            author: String? = nil,
            releaseDate: String? = nil,
            feedUrl: String? = nil,
            imageUrl: String? = nil,
            itunesPageUrl: String? = nil,
            itunesId: String? = nil,
            itunesArtistId: String? = nil,
            type: String? = nil
        ) {
            self.title = title
            self.subtitle = subtitle
            self.authors = authors
            self.narrators = narrators
            self.series = series
            self.genres = genres
            self.publishedYear = publishedYear
            self.publishedDate = publishedDate
            self.publisher = publisher
            self.description = description
            self.isbn = isbn
            self.asin = asin
            self.language = language
            self.explicit = explicit
            self.abridged = abridged
            self.author = author
            self.releaseDate = releaseDate
            self.feedUrl = feedUrl
            self.imageUrl = imageUrl
            self.itunesPageUrl = itunesPageUrl
            self.itunesId = itunesId
            self.itunesArtistId = itunesArtistId
            self.type = type
        }
    }

    /// An author name supplied in a book metadata update.
    public struct LibraryItemMediaAuthorPayload: Encodable, Sendable {
        /// The author name to associate with the book.
        public let name: String

        /// Creates an author association by name.
        public init(name: String) {
            self.name = name
        }
    }

    /// A series name and optional sequence supplied in a book metadata update.
    public struct LibraryItemMediaSeriesPayload: Encodable, Sendable {
        /// The series name to associate with the book.
        public let name: String

        /// The book's sequence within the series.
        public let sequence: String?

        /// Creates a series association with an optional book sequence.
        public init(name: String, sequence: String? = nil) {
            self.name = name
            self.sequence = sequence
        }
    }
}
