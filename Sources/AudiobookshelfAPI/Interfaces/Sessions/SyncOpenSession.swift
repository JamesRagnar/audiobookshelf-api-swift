//
//  SyncOpenSession.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-12-03.
//

import Foundation
import RagnarNetworking

/// Syncs the position of an open listening session and returns the status text `OK`.
public struct SyncOpenSession: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Sync Open Session Request
        ///
        /// - Parameters:
        ///   - sessionID: The ID of the listening session.
        ///   - currentTime: The current time (in seconds) of the playback position.
        ///   - timeListened: The amount of time (in seconds) the user has spent listening since the last session sync.
        ///   - duration: The total duration in seconds. Zero uses the duration already held by the server.
        public init(
            sessionID: String,
            currentTime: Float,
            timeListened: Float,
            duration: Float
        ) {
            self.path = "/api/session/\(sessionID)/sync"

            self.body = Payload(
                currentTime: currentTime,
                timeListened: timeListened,
                duration: duration
            )
        }

    }

    // MARK: Response

    public typealias Response = String

    public enum AudiobookshelfError: Error, Sendable {

        case forbidden

        case notFound

        case internalServerError

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            /// User is not allowed to access another user's open session.
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// No open session has this ID. Servers before 2.31.0 also use 404 for another user's session.
            .code(404, .error(AudiobookshelfError.notFound)),
            /// There was an error syncing the session.
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )

}

public extension SyncOpenSession.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let currentTime: Float

        let timeListened: Float

        let duration: Float

    }

}
