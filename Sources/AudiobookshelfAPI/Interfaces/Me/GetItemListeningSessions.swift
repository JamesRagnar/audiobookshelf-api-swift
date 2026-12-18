import Foundation
import RagnarNetworking

/// This endpoint retrieves listening sessions for a specific library item or podcast episode.
public struct GetItemListeningSessions: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/item/listening-sessions/{libraryItemId}/{episodeId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve item listening sessions.
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item.
        ///   - episodeId: The podcast episode ID. Required for podcasts and omitted for books.
        ///   - itemsPerPage: The number of listening sessions to retrieve per page.
        ///   - page: The page (0 indexed) to retrieve.
        public init(
            libraryItemId: String,
            episodeId: String? = nil,
            itemsPerPage: Int? = nil,
            page: Int? = nil
        ) {
            if let episodeId = episodeId {
                self.path = "/api/me/item/listening-sessions/\(libraryItemId)/\(episodeId)"
            } else {
                self.path = "/api/me/item/listening-sessions/\(libraryItemId)"
            }

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("itemsPerPage", itemsPerPage?.description)
            queryItems.appendIfPresent("page", page?.description)
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// A page of listening sessions for a library item or podcast episode.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The listening sessions.
        public let sessions: [PlaybackSession]

        /// The total number of sessions.
        public let total: Int

        /// The total number of pages when using this itemsPerPage limit.
        public let numPages: Int

        /// The provided itemsPerPage parameter.
        public let itemsPerPage: Int

        /// The page set in the request.
        public let page: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetItemListeningSessions``.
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
