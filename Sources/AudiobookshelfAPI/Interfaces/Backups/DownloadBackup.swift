//
//  DownloadBackup.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-28.
//

import Foundation
import RagnarNetworking

/// Downloads a backup file. The server can delegate delivery to a reverse proxy using
/// `X-Accel-Redirect`. A direct 204 response carries no file bytes.
public struct DownloadBackup: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Download Backup Request
        ///
        /// - Parameters:
        ///   - backupId: The ID of the backup to download.
        public init(backupId: String) {
            self.path = "/api/backups/\(backupId)/download"
        }

    }

    // MARK: Response

    public typealias Response = Data

    public enum AudiobookshelfError: Error, Sendable {

        case forbidden

        case notFound

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}
