import Foundation
import RagnarNetworking

/// Get online users.
public struct GetOnlineUsers: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/users/online`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/users/online"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/users/online`.
        public init() {}
    }

    // MARK: - Response

    /// Online users and their open playback sessions.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The users with at least one open socket connection.
        public let usersOnline: [PublicUser]

        /// Every open playback session on the server.
        public let openSessions: [PlaybackSession]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetOnlineUsers``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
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
