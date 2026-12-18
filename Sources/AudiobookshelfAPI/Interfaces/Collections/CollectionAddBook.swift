import Foundation
import RagnarNetworking

/// This endpoint adds a book to a collection and returns the collection.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct CollectionAddBook: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/collections/{collectionID}/book`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to add a book to a collection.
        ///
        /// - Parameters:
        ///   - collectionID: The ID of the collection.
        ///   - bookID: The ID of the book library item to add to the collection.
        public init(
            collectionID: String,
            bookID: String
        ) {
            self.path = "/api/collections/\(collectionID)/book"

            self.body = Payload(id: bookID)
        }
    }

    // MARK: - Response

    /// The visible collection, or JSON null after a successful permission-filtered mutation.
    public typealias Response = Collection?

    // MARK: - Errors

    /// Endpoint failures reported by ``CollectionAddBook``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The item belongs to a different library or is already in the collection (HTTP 400).
        case badRequest

        /// A user with update permissions is required to update collections (HTTP 403).
        case forbidden

        /// The collection is missing or inaccessible, or the provided library item does not exist (HTTP 404).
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

extension CollectionAddBook.Request {
    /// The JSON body encoded by ``CollectionAddBook/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let id: String
    }
}
