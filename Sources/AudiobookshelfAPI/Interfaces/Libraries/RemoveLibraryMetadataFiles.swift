//
//  RemoveLibraryMetadataFiles.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Remove all metadata files from a library.
public struct RemoveLibraryMetadataFiles: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// - Parameter fileExtension: `abs` selects metadata.abs; omission selects metadata.json.
        public init(libraryId: String, fileExtension: String? = nil) {
            self.path = "/api/libraries/\(libraryId)/remove-metadata"
            self.queryItems = fileExtension.map { [URLQueryItem(name: "ext", value: $0)] }
        }

    }

    // MARK: Response

    public typealias Response = RemoveMetadataFilesResponse

    public enum AudiobookshelfError: Error, Sendable {

        case forbidden

        case notFound

        /// The `limit` or `page` query parameter was not a non-negative integer.
        case badRequest

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}

public extension RemoveLibraryMetadataFiles {

    struct RemoveMetadataFilesResponse: Decodable, Sendable, InterfaceResponse {

        public let found: Int

        /// Omitted when no matching metadata files were found.
        public let removed: Int?

    }

}
