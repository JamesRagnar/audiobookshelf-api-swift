import Foundation
import RagnarNetworking

/// Open an RSS feed for a collection.
public struct OpenFeedForCollection: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/feeds/collection/{collectionId}/open`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to open feed for collection.
        ///
        /// - Parameters:
        ///   - collectionId: The ID of the collection.
        ///   - serverAddress: The server address for the RSS feed.
        ///   - slug: The slug for the RSS feed URL.
        ///   - preventIndexing: Whether to prevent search engine indexing.
        ///   - ownerName: Optional owner name for the feed.
        ///   - ownerEmail: Optional owner email for the feed.
        public init(
            collectionId: String,
            serverAddress: String,
            slug: String,
            preventIndexing: Bool? = nil,
            ownerName: String? = nil,
            ownerEmail: String? = nil
        ) {
            self.path = "/api/feeds/collection/\(collectionId)/open"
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

    /// The RSS feed opened for the collection.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The open RSS feed returned by the operation.
        public let feed: RSSFeed
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``OpenFeedForCollection``.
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

extension OpenFeedForCollection.Request {
    /// The JSON body encoded by ``OpenFeedForCollection/Request``.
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
