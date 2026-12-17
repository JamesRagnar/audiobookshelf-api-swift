//
//  SyncLocalSession.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-23.
//

import Foundation
import RagnarNetworking

/// This endpoint syncs a local playback session from the client to the server.
public struct SyncLocalSession: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String = "/api/session/local"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = LocalPlaybackSession

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Sync Local Session Request
        ///
        /// - Parameter session: The local playback session data to sync with the server.
        public init(session: LocalPlaybackSession) {
            self.body = session
        }

    }

    // MARK: Response

    public typealias Response = EmptyResponse

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        /// The server denies this operation for the authenticated user (2.39.0+).
        case forbidden

        case internalServerError

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            /// Invalid request data.
            .code(400, .error(AudiobookshelfError.badRequest)),
            /// A non-admin tried to update another user's stored session (2.39.0+).
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// Syncing failed.
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )

}

public extension SyncLocalSession.Request {

    /// A local playback session to be synced with the server.
    /// This represents the client-side data sent when syncing local session state.
    struct LocalPlaybackSession: RequestBody, Encodable, Sendable {

        /// Client-generated session identifier. Legacy play_local_ IDs can be replaced by server UUIDs.
        public let id: String

        /// The ID of the library item.
        public let libraryItemId: String

        /// The ID of the podcast episode. Optional, only for podcast episodes.
        public let episodeId: String?

        /// The media type of the library item.
        public let mediaType: String

        /// The total duration (in seconds) of the playing item.
        public let duration: Float

        /// The current time (in seconds) of the playback position.
        public let currentTime: Float

        /// The time (in seconds) where the playback session started.
        public let startTime: Float

        /// The amount of time (in seconds) the user has spent listening.
        public let timeListening: Float

        /// The time (in ms since POSIX epoch) when the session was started.
        public let startedAt: Int

        /// The time (in ms since POSIX epoch) when the session was last updated.
        public let updatedAt: Int

        public init(
            id: String,
            libraryItemId: String,
            episodeId: String? = nil,
            mediaType: String,
            duration: Float,
            currentTime: Float,
            startTime: Float,
            timeListening: Float,
            startedAt: Int,
            updatedAt: Int
        ) {
            self.id = id
            self.libraryItemId = libraryItemId
            self.episodeId = episodeId
            self.mediaType = mediaType
            self.duration = duration
            self.currentTime = currentTime
            self.startTime = startTime
            self.timeListening = timeListening
            self.startedAt = startedAt
            self.updatedAt = updatedAt
        }

    }

}
