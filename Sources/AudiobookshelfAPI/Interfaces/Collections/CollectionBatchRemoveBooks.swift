import Foundation
import RagnarNetworking

/// This endpoint batch removes books from a collection and returns the collection.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct CollectionBatchRemoveBooks: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/collections/{collectionID}/batch/remove`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove books from a collection.
        ///
        /// - Parameters:
        ///   - collectionID: The ID of the collection.
        ///   - bookIDs: The IDs of the book library items to remove from the collection.
        public init(
            collectionID: String,
            bookIDs: [String]
        ) {
            self.path = "/api/collections/\(collectionID)/batch/remove"
            self.body = Payload(books: bookIDs)
        }
    }

    // MARK: - Response

    /// The visible collection, or JSON null after a successful permission-filtered mutation.
    public typealias Response = Collection?

    // MARK: - Errors

    /// Endpoint failures reported by ``CollectionBatchRemoveBooks``.
    public enum AudiobookshelfError: Error, Sendable {
        /// A user with update permissions is required to update collections (HTTP 403).
        case forbidden

        /// No collection with the specified ID exists (HTTP 404).
        case notFound

        /// The provided books array must not be empty (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension CollectionBatchRemoveBooks.Request {
    /// The JSON body encoded by ``CollectionBatchRemoveBooks/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let books: [String]
    }
}
