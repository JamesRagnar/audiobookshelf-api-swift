import Foundation
import RagnarNetworking

/// This endpoint retrieves your listening sessions.
public struct GetYourListeningSessions: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/listening-sessions`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/me/listening-sessions"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve your listening sessions.
        ///
        /// - Parameters:
        ///   - itemsPerPage: The number of listening sessions to retrieve per page. The server defaults to 10.
        ///   - page: The page (0 indexed) to retrieve. The server defaults to 0.
        public init(
            itemsPerPage: Int? = nil,
            page: Int? = nil
        ) {
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("itemsPerPage", itemsPerPage?.description)
            queryItems.appendIfPresent("page", page?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// A page of the authenticated user's listening history.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The total number of listening sessions.
        public let total: Int

        /// The total number of pages when using this itemsPerPage limit.
        public let numPages: Int

        /// The provided page parameter.
        public let page: Int

        /// The provided itemsPerPage parameter.
        public let itemsPerPage: Int

        /// The requested listening sessions.
        public let sessions: [PlaybackSession]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
