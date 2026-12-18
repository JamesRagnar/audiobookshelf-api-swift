import Foundation
import RagnarNetworking

/// This endpoint removes an item from a playlist and returns the updated playlist.
/// Then, if the playlist is empty, it will be deleted.
public struct RemovePlaylistItem: Interface {
    // MARK: - Request

    /// Parameters for `DELETE RemovePlaylistItem`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove playlist item.
        ///
        /// - Parameters:
        ///   - playlistID: The ID of the playlist.
        ///   - libraryItemID: The ID of the library item the playlist item to remove is for.
        ///   - episodeID: The ID of the podcast episode the playlist item to remove is for.
        public init(
            playlistID: String,
            libraryItemID: String,
            episodeID: String? = nil
        ) {
            var path: String = "/api/playlists/\(playlistID)/item/\(libraryItemID)"
            if let episodeID {
                path += "/\(episodeID)"
            }
            self.path = path
        }
    }

    // MARK: - Response

    /// The result returned by ``RemovePlaylistItem``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``RemovePlaylistItem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The playlist does not belong to the authenticated user (HTTP 403).
        case forbidden

        /// No playlist with the provided ID exists, or the playlist does not contain the provided item (HTTP 404).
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
