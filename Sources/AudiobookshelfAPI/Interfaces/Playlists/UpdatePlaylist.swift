import Foundation
import RagnarNetworking

/// This endpoint updates a playlist and returns it.
public struct UpdatePlaylist: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/playlists/{playlistID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update playlist.
        ///
        /// - Parameters:
        ///   - playlistID: The ID of the playlist.
        ///   - name: The playlist's name.
        ///   - description: The playlist's new description. The server ignores an empty string.
        ///   - coverPath: Legacy field ignored by the server.
        ///   - items: Optional array of playlist items for reordering.
        ///            Must contain ALL existing items in the new order.
        public init(
            playlistID: String,
            name: String,
            description: String? = nil,
            coverPath: String? = nil,
            items: [PlaylistItem]? = nil
        ) {
            self.path = "/api/playlists/\(playlistID)"
            self.body = Payload(
                name: name,
                description: description,
                coverPath: coverPath,
                items: items?.map {
                    Item(libraryItemId: $0.libraryItemId, episodeId: $0.episodeId)
                }
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``UpdatePlaylist``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdatePlaylist``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The item order or submitted item references are invalid (HTTP 400).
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

extension UpdatePlaylist.Request {
    /// The JSON body encoded by ``UpdatePlaylist/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let name: String

        let description: String?

        let coverPath: String?

        /// Optional array of playlist items for reordering existing items.
        /// Must contain all existing items in the desired order.
        let items: [Item]?
    }

    /// Request-specific model for playlist items in update body.
    /// Only includes the minimal fields required by the server.
    public struct Item: Encodable, Sendable {
        /// The ID of the library item.
        let libraryItemId: String

        /// The ID of the podcast episode (if applicable).
        let episodeId: String?
    }
}
