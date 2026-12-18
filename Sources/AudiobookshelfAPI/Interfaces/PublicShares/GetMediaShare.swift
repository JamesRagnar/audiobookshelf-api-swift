import Foundation
import RagnarNetworking

/// Get a publicly shared media item by slug.
public struct GetMediaShare: Interface {
    // MARK: - Request

    /// Parameters for `GET /public/share/{slug}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to retrieve media share.
        ///
        /// - Parameters:
        ///   - slug: The unique share identifier.
        ///   - startTime: Optional start time in seconds.
        public init(
            slug: String,
            startTime: Int? = nil
        ) {
            self.path = "/public/share/\(slug)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("t", startTime?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// Public share details and the playback session established for that share.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The share identifier.
        public let id: String

        /// The identifier of the shared media entity.
        public let mediaItemId: String

        /// The media entity category represented by the share.
        public let mediaItemType: String

        /// The public share URL slug.
        public let slug: String

        /// Optional wire expiresAt, ISO-8601 date (2.26.0+); missing/null means permanent.
        public let expiresAt: Date?

        /// Required wire createdAt, ISO-8601 date (2.26.0+).
        public let createdAt: Date

        /// Required wire updatedAt, ISO-8601 date (2.26.0+).
        public let updatedAt: Date

        /// Whether the share permits downloading.
        public let isDownloadable: Bool

        /// The playback session created for access through this share.
        public let playbackSession: PlaybackSession

        private enum CodingKeys: CodingKey {
            case id
            case mediaItemId
            case mediaItemType
            case slug
            case expiresAt
            case createdAt
            case updatedAt
            case isDownloadable
            case playbackSession
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            mediaItemId = try container.decode(String.self, forKey: .mediaItemId)
            mediaItemType = try container.decode(String.self, forKey: .mediaItemType)
            slug = try container.decode(String.self, forKey: .slug)
            expiresAt = try container.decodeISODateIfPresent(forKey: .expiresAt)
            createdAt = try container.decodeISODate(forKey: .createdAt)
            updatedAt = try container.decodeISODate(forKey: .updatedAt)
            isDownloadable = try container.decode(Bool.self, forKey: .isDownloadable)
            playbackSession = try container.decode(PlaybackSession.self, forKey: .playbackSession)
        }
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetMediaShare``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}
