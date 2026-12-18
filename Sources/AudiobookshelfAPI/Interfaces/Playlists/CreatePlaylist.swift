import Foundation
import RagnarNetworking

/// This endpoint creates a playlist and returns it.
public struct CreatePlaylist: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/playlists`.
    public struct Request: InterfaceRequest {
        /// An Encodable version of PlaylistItem,
        /// including only the parameters required to add the Item to a Playlist
        public struct Item: Encodable, Sendable {
            /// The ID of the library item the playlist item is for.
            public let libraryItemId: String

            /// The ID of the podcast episode the playlist item is for.
            public let episodeId: String?

            /// Identifies a library item and optional podcast episode for the new playlist.
            public init(
                libraryItemId: String,
                episodeId: String? = nil
            ) {
                self.libraryItemId = libraryItemId
                self.episodeId = episodeId
            }
        }

        public let method: RequestMethod = .post

        public let path: String = "/api/playlists"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to create playlist.
        ///
        /// - Parameters:
        ///   - libraryId: The ID of the library the playlist belongs to.
        ///   - name: The playlist's name.
        ///   - description: The playlist's description.
        ///   - coverPath: Legacy field ignored by the server.
        ///   - items: The items in the playlist. Supply either books or podcast episodes from the same library.
        public init(
            libraryId: String,
            name: String,
            description: String? = nil,
            coverPath: String? = nil,
            items: [Item]? = nil
        ) {
            self.body = Payload(
                libraryId: libraryId,
                name: name,
                description: description,
                coverPath: coverPath,
                items: items
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``CreatePlaylist``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``CreatePlaylist``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The provided playlist data was invalid (HTTP 400).
        case badRequest

        /// The requested library is not accessible to the user (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension CreatePlaylist.Request {
    /// The JSON body encoded by ``CreatePlaylist/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryId: String

        let name: String

        let description: String?

        let coverPath: String?

        let items: [Item]?
    }
}
