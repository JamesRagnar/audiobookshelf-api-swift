//
//  GetEbookFile.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2025-01-27.
//

import Foundation
import RagnarNetworking

/// Get ebook file for reading.
public struct GetEbookFile: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Get Ebook File Request
        ///
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item.
        ///   - fileId: The server file inode. Omit to select the current primary ebook;
        ///     supply to select a specific ebook, including a supplementary file.
        public init(libraryItemId: String, fileId: String? = nil) {
            if let fileId = fileId {
                self.path = "/api/items/\(libraryItemId)/ebook/\(fileId)"
            } else {
                self.path = "/api/items/\(libraryItemId)/ebook"
            }
        }
    }

    // MARK: Response

    public typealias Response = Data

    public enum AudiobookshelfError: Error, Sendable {

        case internalServerError
        case badRequest
        case notFound
        /// You do not have access to this library item, or you lack the required permission.
        case forbidden

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(500, .error(AudiobookshelfError.internalServerError)),
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
