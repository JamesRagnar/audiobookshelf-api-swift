import Foundation
import RagnarNetworking

/// Get a user's listening sessions with pagination.
public struct GetUserListeningSessions: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/users/{userId}/listening-sessions`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/users/{userId}/listening-sessions`.
        public init(
            userId: String,
            page: Int? = nil,
            itemsPerPage: Int? = nil
        ) {
            self.path = "/api/users/\(userId)/listening-sessions"
            var items: [URLQueryItem] = []
            items.appendIfPresent("page", page?.description)
            items.appendIfPresent("itemsPerPage", itemsPerPage?.description)
            self.queryItems = items.isEmpty ? nil : items
        }
    }

    // MARK: - Response

    /// The result returned by ``GetUserListeningSessions``.
    public typealias Response = PaginatedResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``GetUserListeningSessions``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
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

extension GetUserListeningSessions {
    /// A page of stored listening sessions for the requested user.
    public struct PaginatedResponse: Decodable, Sendable, InterfaceResponse {
        /// The total number of matching listening sessions.
        public let total: Int

        /// The number of result pages.
        public let numPages: Int

        /// The zero-based result page.
        public let page: Int

        /// The number of results requested per page.
        public let itemsPerPage: Int

        /// The playback sessions on this page.
        public let sessions: [PlaybackSession]
    }
}
