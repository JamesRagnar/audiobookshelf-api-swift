import Foundation
import RagnarNetworking

/// This endpoint batch removes items from a playlist and returns the updated playlist.
/// Then, if the playlist is empty, it will be deleted.
public struct PlaylistBatchRemoveItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/playlists/{playlistID}/batch/remove`.
    public struct Request: InterfaceRequest {
        /// A library-item and optional episode pair to remove from the playlist.
        public struct Item: Encodable, Sendable {
            /// The ID of the library item the playlist item is for.
            public let libraryItemId: String

            /// The ID of the podcast episode the playlist item is for.
            public let episodeId: String?

            /// Identifies a library item and optional podcast episode to remove.
            public init(
                libraryItemId: String,
                episodeId: String?
            ) {
                self.libraryItemId = libraryItemId
                self.episodeId = episodeId
            }
        }

        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove items from a playlist.
        ///
        /// - Parameters:
        ///   - playlistID: The ID of the playlist.
        ///   - items: The nonempty list of items to remove. Items absent from the playlist are ignored.
        public init(
            playlistID: String,
            items: [Item]
        ) {
            self.path = "/api/playlists/\(playlistID)/batch/remove"
            self.body = Payload(items: items)
        }
    }

    // MARK: - Response

    /// The result returned by ``PlaylistBatchRemoveItems``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``PlaylistBatchRemoveItems``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The item list is empty or invalid (HTTP 400).
        case badRequest

        /// The playlist does not belong to the authenticated user (HTTP 403).
        case forbidden

        /// No playlist with the provided ID exists (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension PlaylistBatchRemoveItems.Request {
    /// The JSON body encoded by ``PlaylistBatchRemoveItems/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let items: [Item]
    }
}
