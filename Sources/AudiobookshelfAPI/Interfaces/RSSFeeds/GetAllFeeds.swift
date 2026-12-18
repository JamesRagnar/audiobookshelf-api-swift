import Foundation
import RagnarNetworking

/// Get all RSS feeds.
public struct GetAllFeeds: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/feeds`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/feeds"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/feeds`.
        public init() {}
    }

    // MARK: - Response

    /// The result returned by ``GetAllFeeds``.
    public typealias Response = RSSFeedListResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAllFeeds``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Only admins may manage RSS feeds (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension GetAllFeeds {
    /// Expanded and minified RSS feed listings.
    public struct RSSFeedListResponse: Decodable, Sendable, InterfaceResponse {
        /// The RSS feeds returned by the operation.
        public let feeds: [RSSFeed]

        /// The feed entries returned in minified form.
        public let minified: [RSSFeed]
    }
}
