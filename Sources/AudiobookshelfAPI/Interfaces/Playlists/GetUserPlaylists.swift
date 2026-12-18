import Foundation
import RagnarNetworking

/// This endpoint retrieves all playlists belonging to the authenticated user.
public struct GetUserPlaylists: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/playlists`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/playlists"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve user playlists.
        public init() {}
    }

    // MARK: - Response

    /// The authenticated user's playlists.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The playlists returned for the user.
        public let playlists: [Playlist]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
