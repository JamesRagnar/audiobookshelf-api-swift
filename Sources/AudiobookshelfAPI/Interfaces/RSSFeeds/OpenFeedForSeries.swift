import Foundation
import RagnarNetworking

/// Open an RSS feed for a series.
public struct OpenFeedForSeries: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/feeds/series/{seriesId}/open`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to open feed for series.
        ///
        /// - Parameters:
        ///   - seriesId: The ID of the series.
        ///   - serverAddress: The server address for the RSS feed.
        ///   - slug: The slug for the RSS feed URL.
        ///   - preventIndexing: Whether to prevent search engine indexing.
        ///   - ownerName: Optional owner name for the feed.
        ///   - ownerEmail: Optional owner email for the feed.
        public init(
            seriesId: String,
            serverAddress: String,
            slug: String,
            preventIndexing: Bool? = nil,
            ownerName: String? = nil,
            ownerEmail: String? = nil
        ) {
            self.path = "/api/feeds/series/\(seriesId)/open"
            self.body = Payload(
                serverAddress: serverAddress,
                slug: slug,
                metadataDetails: MetadataDetails(
                    preventIndexing: preventIndexing,
                    ownerName: ownerName,
                    ownerEmail: ownerEmail
                )
            )
        }
    }

    // MARK: - Response

    /// The RSS feed opened for the series.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The open RSS feed returned by the operation.
        public let feed: RSSFeed
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``OpenFeedForSeries``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalError

        /// Only admins may manage RSS feeds (HTTP 403).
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

extension OpenFeedForSeries.Request {
    /// The JSON body encoded by ``OpenFeedForSeries/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let serverAddress: String

        let slug: String

        let metadataDetails: MetadataDetails?
    }

    /// Channel metadata supplied when opening the RSS feed.
    public struct MetadataDetails: Encodable, Sendable {
        let preventIndexing: Bool?

        let ownerName: String?

        let ownerEmail: String?
    }
}
