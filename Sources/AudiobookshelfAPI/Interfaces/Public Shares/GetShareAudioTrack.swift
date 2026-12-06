//
//  GetShareAudioTrack.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-28.
//

import Foundation
import RagnarNetworking

/// Get an audio track from a public share.
/// Requires the share_session_id cookie established by GetMediaShare.
public struct GetShareAudioTrack: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Get Share Audio Track Request
        ///
        /// - Parameters:
        ///   - slug: The unique share identifier.
        ///   - trackIndex: The server-provided audio track index.
        public init(
            slug: String,
            trackIndex: Int
        ) {
            self.path = "/public/share/\(slug)/track/\(trackIndex)"
        }

    }

    // MARK: Response

    public typealias Response = Data

    public enum AudiobookshelfError: Error, Sendable {

        case notFound

        case internalError

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )

}
