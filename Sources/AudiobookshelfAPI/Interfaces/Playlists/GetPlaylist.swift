import Foundation
import RagnarNetworking

/// This endpoint retrieves a playlist.
public struct GetPlaylist: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/playlists/{playlistID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve playlist.
        ///
        /// - Parameter playlistID: The ID of the playlist.
        public init(playlistID: String) {
            self.path = "/api/playlists/\(playlistID)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetPlaylist``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``GetPlaylist``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The playlist does not belong to the authenticated user (HTTP 403).
        case forbidden

        /// No playlist with the provided ID exists (HTTP 404).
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
