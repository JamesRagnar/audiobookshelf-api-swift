import Foundation
import RagnarNetworking

/// This endpoint adds an item to a playlist and returns the updated playlist.
public struct PlaylistAddItem: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/playlists/{playlistID}/item`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to add an item to a playlist.
        ///
        /// - Parameters:
        ///   - playlistID: The ID of the playlist.
        ///   - libraryItemID: The ID of the library item the playlist item is for.
        ///   - episodeID: The ID of the podcast episode the playlist item is for.
        public init(
            playlistID: String,
            libraryItemID: String,
            episodeID: String? = nil
        ) {
            self.path = "/api/playlists/\(playlistID)/item"
            self.body = Payload(
                libraryItemId: libraryItemID,
                episodeId: episodeID
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``PlaylistAddItem``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``PlaylistAddItem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// No library item with the provided ID exists, the library item is in a different library from the playlist,
        /// the library item is already in the playlist, the library item is not a podcast and an episodeId was
        /// provided, the library item is a podcast and an episodeId was not provided, or no podcast episode with the
        /// provided ID exists in the library item (HTTP 400).
        case badRequest

        /// The playlist does not belong to the authenticated user (HTTP 403).
        case forbidden

        /// No playlist with the provided ID exists (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension PlaylistAddItem.Request {
    /// The JSON body encoded by ``PlaylistAddItem/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemId: String

        let episodeId: String?
    }
}
