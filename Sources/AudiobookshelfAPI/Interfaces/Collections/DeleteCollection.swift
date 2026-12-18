import Foundation
import RagnarNetworking

/// This endpoint deletes a collection from the database.
public struct DeleteCollection: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/collections/{collectionID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete collection.
        ///
        /// - Parameter collectionID: The ID of the collection.
        public init(collectionID: String) {
            self.path = "/api/collections/\(collectionID)"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteCollection``.
    public enum AudiobookshelfError: Error, Sendable {
        /// A user with delete permissions is required to delete a collection (HTTP 403).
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
