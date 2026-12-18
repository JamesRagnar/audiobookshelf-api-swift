import Foundation
import RagnarNetworking

/// Remove a book from a collection.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. A genuinely empty collection returns an object with an empty books array.
public struct CollectionRemoveBook: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/collections/{collectionID}/book/{bookID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove book from collection.
        ///
        /// - Parameters:
        ///   - collectionID: The ID of the collection.
        ///   - bookID: The ID of the library item to remove.
        ///             Note: Despite the name, pass the libraryItemId here.
        public init(
            collectionID: String,
            bookID: String
        ) {
            self.path = "/api/collections/\(collectionID)/book/\(bookID)"
        }
    }

    // MARK: - Response

    /// The visible collection, or JSON null after a successful permission-filtered mutation.
    public typealias Response = Collection?

    // MARK: - Errors

    /// Endpoint failures reported by ``CollectionRemoveBook``.
    public enum AudiobookshelfError: Error, Sendable {
        /// On 2.38.0+, removing a book requires update permission. Whole-collection deletion requires delete permission
        /// (HTTP 403).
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
