import Foundation
import RagnarNetworking

/// This endpoint batch adds books to a collection and returns the collection.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct CollectionBatchAddBooks: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/collections/{collectionID}/batch/add`.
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

    // MARK: - Response

    /// The visible collection, or JSON null after a successful permission-filtered mutation.
    public typealias Response = Collection?

    // MARK: - Errors

    /// Endpoint failures reported by ``CollectionBatchAddBooks``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The request supplied no valid book library item IDs for this collection's library (HTTP 400).
        case badRequest

        /// A user with update permissions is required to update collections (HTTP 403).
        case forbidden

        /// No collection with the specified ID exists (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension CollectionBatchAddBooks.Request {
    /// The JSON body encoded by ``CollectionBatchAddBooks/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let books: [String]
    }
}
