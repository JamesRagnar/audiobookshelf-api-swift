import Foundation
import RagnarNetworking

/// This endpoint updates a collection and returns it.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct UpdateCollection: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/collections/{collectionID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update collection.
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

    // MARK: - Response

    /// The visible collection, or JSON null after a successful permission-filtered mutation.
    public typealias Response = Collection?

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateCollection``.
    public enum AudiobookshelfError: Error, Sendable {
        /// A user with update permissions is required to update collections (HTTP 403).
        case forbidden

        /// No collection with the specified ID exists (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension UpdateCollection.Request {
    /// The JSON body encoded by ``UpdateCollection/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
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
