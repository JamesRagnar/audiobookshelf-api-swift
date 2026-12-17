//
//  PlaylistBatchAddItems.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-26.
//

import Foundation
import RagnarNetworking

/// This endpoint batch adds items to a playlist and returns the updated playlist.
public struct PlaylistBatchAddItems: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public struct Item: Encodable, Sendable {

            /// The ID of the library item the playlist item is for.
            public let libraryItemId: String

            /// The ID of the podcast episode the playlist item is for.
            public let episodeId: String?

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

        /// Playlist Batch Add Items Request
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

    // MARK: Response

    public typealias Response = Playlist

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        case forbidden

        case notFound

        case internalError

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            /// The item list is empty, invalid, or references missing library items.
            .code(400, .error(AudiobookshelfError.badRequest)),
            /// The playlist does not belong to the authenticated user.
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// The playlist does not exist or belongs to an inaccessible library.
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )

}

public extension PlaylistBatchAddItems.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        public let items: [Item]

    }

}
