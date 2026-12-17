//
//  CollectionBatchAddBooks.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-26.
//

import Foundation
import RagnarNetworking

/// This endpoint batch adds books to a collection and returns the collection.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct CollectionBatchAddBooks: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Collection Batch Add Books
        ///
        /// - Parameters:
        ///   - collectionID: The ID of the collection.
        ///   - bookIDs: The IDs of the book library items to add to the collection.
        public init(
            collectionID: String,
            bookIDs: [String]
        ) {
            self.path = "/api/collections/\(collectionID)/batch/add"
            self.body = Payload(books: bookIDs)
        }

    }

    // MARK: Response

    public typealias Response = Collection?

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        case forbidden

        case notFound

        case internalError

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            /// The request supplied no valid book library item IDs for this collection's library.
            .code(400, .error(AudiobookshelfError.badRequest)),
            /// A user with update permissions is required to update collections.
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// No collection with the specified ID exists.
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )

}

public extension CollectionBatchAddBooks.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let books: [String]

    }

}
