import Foundation
import RagnarNetworking

/// This endpoint creates a collection and returns it.
///
/// On server 2.38.0+, results are filtered for the requesting user's tag and explicit-content permissions.
/// A successful mutation can return JSON `null` when a nonempty collection has no visible books.
/// This decodes to nil and does not mean the mutation failed. A partially visible collection contains
/// only visible books. The server requires at least one valid book library item at creation.
public struct CreateCollection: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/collections`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/collections"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to create collection.
        ///
        /// - Parameters:
        ///   - libraryID: The ID of the library the collection belongs to.
        ///   - name: The name of the collection.
        ///   - description: The collection's description.
        ///   - books: The IDs of book library items to add. The server requires a nonempty list.
        public init(
            libraryID: String,
            name: String,
            description: String? = nil,
            books: [String]? = nil
        ) {
            let body = Payload(
                libraryID: libraryID,
                name: name,
                description: description,
                books: books
            )

            self.body = body
        }
    }

    // MARK: - Response

    /// The visible collection, or JSON null after a successful permission-filtered mutation.
    public typealias Response = Collection?

    // MARK: - Errors

    /// Endpoint failures reported by ``CreateCollection``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Missing or invalid collection data or books (HTTP 400).
        case badRequest

        /// Update permission and library access are required (HTTP 403).
        case forbidden

        /// The server could not commit the collection (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension CreateCollection.Request {
    /// The JSON body encoded by ``CreateCollection/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryID: String

        let name: String

        let description: String?

        let books: [String]?

        private enum CodingKeys: String, CodingKey {
            case libraryID = "libraryId"
            case name
            case description
            case books
        }
    }
}
