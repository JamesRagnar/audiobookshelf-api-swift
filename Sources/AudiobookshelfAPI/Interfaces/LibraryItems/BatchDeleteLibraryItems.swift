import Foundation
import RagnarNetworking

/// Batch delete library items by their IDs.
/// `hardDelete` also removes their files; omission preserves files.
public struct BatchDeleteLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/batch/delete`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/items/batch/delete"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete a batch of library items.
        ///
        /// - Parameter libraryItemIds: Array of library item IDs to delete.
        /// - Parameters:
        ///   - hardDelete: Whether to request hard deletion; nil leaves the query parameter unspecified.
        public init(libraryItemIds: [String], hardDelete: Bool? = nil) {
            self.body = Payload(libraryItemIds: libraryItemIds)
            self.queryItems = hardDelete.map { [URLQueryItem(name: "hard", value: $0 ? "1" : "0")] }
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchDeleteLibraryItems``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension BatchDeleteLibraryItems.Request {
    /// The JSON body encoded by ``BatchDeleteLibraryItems/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemIds: [String]
    }
}
