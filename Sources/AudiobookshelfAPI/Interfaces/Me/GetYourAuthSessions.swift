import Foundation
import RagnarNetworking

/// This endpoint retrieves your active authentication sessions, one per device that holds a refresh token.
///
/// Use `DeleteYourAuthSession` to log out an individual device.
///
/// - Note: Requires server `>= 2.36.0`. Guest users always receive an empty page rather than an error.
public struct GetYourAuthSessions: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/sessions`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/me/sessions"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]?

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve your auth sessions.
        ///
        /// - Parameters:
        ///   - itemsPerPage: The number of sessions to retrieve per page. The server defaults to 10.
        ///   - page: The page (0 indexed) to retrieve. The server defaults to 0.
        ///   - refreshToken: The JWT refresh token for the current session. When provided, the server can
        ///     mark the matching session with `current`. A refresh_token cookie takes precedence.
        ///     Without either credential, every session reports `current` as false.
        public init(
            itemsPerPage: Int? = nil,
            page: Int? = nil,
            refreshToken: String? = nil
        ) {
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("itemsPerPage", itemsPerPage?.description)
            queryItems.appendIfPresent("page", page?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems

            if let refreshToken {
                self.headers = ["x-refresh-token": refreshToken]
            } else {
                self.headers = nil
            }
        }
    }

    // MARK: - Response

    /// A page of the authenticated user's authentication sessions.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The total number of active sessions.
        public let total: Int

        /// The total number of pages when using this itemsPerPage limit.
        public let numPages: Int

        /// The provided page parameter.
        public let page: Int

        /// The provided itemsPerPage parameter.
        public let itemsPerPage: Int

        /// The requested sessions, ordered by most recently refreshed first.
        public let sessions: [AuthSession]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
