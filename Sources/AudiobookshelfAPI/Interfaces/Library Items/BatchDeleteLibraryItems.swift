//
//  BatchDeleteLibraryItems.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Batch delete library items by their IDs.
/// `hardDelete` also removes their files; omission preserves files.
public struct BatchDeleteLibraryItems: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String = "/api/items/batch/delete"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Batch Delete Library Items Request
        ///
        /// - Parameter libraryItemIds: Array of library item IDs to delete.
        public init(libraryItemIds: [String], hardDelete: Bool? = nil) {
            self.body = Payload(libraryItemIds: libraryItemIds)
            self.queryItems = hardDelete.map { [URLQueryItem(name: "hard", value: $0 ? "1" : "0")] }
        }

    }

    // MARK: Response

    public typealias Response = EmptyResponse

    public enum AudiobookshelfError: Error, Sendable {
        case badRequest
        case forbidden
        case notFound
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

public extension BatchDeleteLibraryItems.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let libraryItemIds: [String]

    }

}
