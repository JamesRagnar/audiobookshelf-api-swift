import Foundation
import RagnarNetworking

/// This endpoint batch adds items to a playlist and returns the updated playlist.
public struct PlaylistBatchAddItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/playlists/{playlistID}/batch/add`.
    public struct Request: InterfaceRequest {
        /// A library-item and optional episode pair to add to the playlist.
        public struct Item: Encodable, Sendable {
            /// The ID of the library item the playlist item is for.
            public let libraryItemId: String

            /// The ID of the podcast episode the playlist item is for.
            public let episodeId: String?

            /// Identifies a library item and optional podcast episode to add.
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

        /// Creates a request to add items to a playlist.
        ///
        /// - Parameters:
        ///   - playlistID: The ID of the playlist.
        ///   - items: The nonempty list of items to add to the playlist.
        public init(
            playlistID: String,
            items: [Item]
        ) {
            self.path = "/api/playlists/\(playlistID)/batch/add"
            self.body = Payload(items: items)
        }
    }

    // MARK: - Response

    /// The result returned by ``PlaylistBatchAddItems``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``PlaylistBatchAddItems``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The item list is empty, invalid, or references missing library items (HTTP 400).
        case badRequest

        /// The playlist does not belong to the authenticated user (HTTP 403).
        case forbidden

        /// The playlist does not exist or belongs to an inaccessible library (HTTP 404).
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

extension PlaylistBatchAddItems.Request {
    /// The JSON body encoded by ``PlaylistBatchAddItems/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        /// The library-item and episode pairs to add, in request order.
        public let items: [Item]
    }
}
