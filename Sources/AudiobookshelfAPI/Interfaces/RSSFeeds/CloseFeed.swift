import Foundation
import RagnarNetworking

/// Close an RSS feed.
public struct CloseFeed: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/feeds/{feedId}/close`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to close feed.
        ///
        /// - Parameters:
        ///   - feedId: The ID of the feed to close.
        public init(feedId: String) {
            self.path = "/api/feeds/\(feedId)/close"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``CloseFeed``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// Only admins may manage RSS feeds (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
