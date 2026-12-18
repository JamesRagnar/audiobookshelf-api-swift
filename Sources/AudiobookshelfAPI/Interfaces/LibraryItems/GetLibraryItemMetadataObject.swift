import Foundation
import RagnarNetworking

/// Get a library item's metadata object for external matching.
public struct GetLibraryItemMetadataObject: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/items/{itemId}/metadata-object`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/items/{itemId}/metadata-object`.
        public init(itemId: String) {
            self.path = "/api/items/\(itemId)/metadata-object"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetLibraryItemMetadataObject``.
    public typealias Response = JSONValue

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryItemMetadataObject``.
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
