import Foundation
import RagnarNetworking

/// This endpoint retrieves your listening statistics.
public struct GetYourListeningStats: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/listening-stats`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/me/listening-stats"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve your listening stats.
        public init() {}
    }

    // MARK: - Response

    /// Listening totals, item aggregates and recent sessions for the authenticated user.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Total listening time, in seconds.
        public let totalTime: Double

        /// Listening aggregates keyed by the server's item identifier.
        public let items: [String: ListenedItem]

        /// Listening time in seconds, keyed by date.
        public let days: [String: Double]

        /// Listening time in seconds, keyed by day of the week.
        public let dayOfWeek: [String: Double]

        /// Listening time today, in seconds.
        public let today: Double

        /// The most recent listening sessions included in the statistics.
        public let recentSessions: [PlaybackSession]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}

extension GetYourListeningStats.Response {
    /// Listening time and media metadata aggregated for one item.
    public struct ListenedItem: Sendable {
        /// The ID of the library item you listened to.
        public let id: String

        /// The time (in seconds) you listened to the library item.
        public let timeListening: Double

        /// The metadata of the library item's media.
        /// Can be either book or podcast metadata depending on the media type.
        public let mediaMetadata: MediaMetadata
    }

    /// Book or podcast metadata associated with a listening aggregate.
    public enum MediaMetadata: Sendable {
        case book(BookMetadata)
        case podcast(PodcastMetadata)

        /// The book metadata, if this is a book
        public var book: BookMetadata? {
            if case .book(let metadata) = self {
                return metadata
            }
            return nil
        }

        /// The podcast metadata, if this is a podcast
        public var podcast: PodcastMetadata? {
            if case .podcast(let metadata) = self {
                return metadata
            }
            return nil
        }
    }
}

extension GetYourListeningStats.Response.ListenedItem: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id
        case timeListening
        case mediaMetadata
    }

    enum MediaMetadataCodingKeys: String, CodingKey {
        case author
        case feedUrl
        case imageUrl
        case itunesId
        case itunesPageUrl
        case itunesArtistId
        case releaseDate
        case type
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.timeListening = try container.decode(Double.self, forKey: .timeListening)

        let metadataDecoder = try container.superDecoder(forKey: .mediaMetadata)
        let metadataContainer = try metadataDecoder.container(keyedBy: MediaMetadataCodingKeys.self)

        if metadataContainer.contains(.author)
            || metadataContainer.contains(.feedUrl)
            || metadataContainer.contains(.imageUrl)
            || metadataContainer.contains(.itunesId)
            || metadataContainer.contains(.itunesPageUrl)
            || metadataContainer.contains(.itunesArtistId)
            || metadataContainer.contains(.releaseDate)
            || metadataContainer.contains(.type) {
            self.mediaMetadata = .podcast(
                try container.decode(PodcastMetadata.self, forKey: .mediaMetadata)
            )
        } else {
            self.mediaMetadata = .book(
                try container.decode(BookMetadata.self, forKey: .mediaMetadata)
            )
        }
    }
}
