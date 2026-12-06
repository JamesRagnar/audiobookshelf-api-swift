//
//  UpdateCollection.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-26.
//

import Foundation
import RagnarNetworking

/// This endpoint updates a collection and returns it.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct UpdateCollection: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Update Collection Request
        ///
        /// - Parameters:
        ///   - collectionID: The ID of the collection.
        ///   - libraryID: Legacy field ignored by the server. The collection stays in its existing library.
        ///   - name: The name of the collection.
        ///   - description: The collection's description.
        ///   - books: Reorders existing books by their library item IDs. An empty list leaves the order unchanged.
        public init(
            collectionID: String,
            libraryID: String,
            name: String,
            description: String? = nil,
            books: [String]? = nil
        ) {
            self.path = "/api/collections/\(collectionID)"

            self.body = Payload(
                libraryID: libraryID,
                name: name,
                description: description.map { .value($0) },
                books: books
            )
        }

        /// Updates selected fields without requiring an ignored library identifier.
        public init(collectionID: String, update: Payload) {
            self.path = "/api/collections/\(collectionID)"
            self.body = update
        }

    }

    // MARK: Response

    public typealias Response = Collection?

    public enum AudiobookshelfError: Error, Sendable {

        case forbidden

        case notFound

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            /// A user with update permissions is required to update collections.
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// No collection with the specified ID exists.
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}

public extension UpdateCollection.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let libraryID: String?

        let name: String?

        let description: NullableUpdate<String>?

        let books: [String]?

        /// Omits unchanged fields. Use `.null` to clear the collection description.
        public init(name: String? = nil, description: NullableUpdate<String>? = nil, books: [String]? = nil) {
            self.libraryID = nil
            self.name = name
            self.description = description
            self.books = books
        }

        init(libraryID: String, name: String, description: NullableUpdate<String>?, books: [String]?) {
            self.libraryID = libraryID
            self.name = name
            self.description = description
            self.books = books
        }

    }

}
