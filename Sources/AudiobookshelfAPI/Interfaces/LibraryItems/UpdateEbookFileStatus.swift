import Foundation
import RagnarNetworking

/// Toggle an ebook file between primary and supplementary status.
public struct UpdateEbookFileStatus: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/items/{itemId}/ebook/{fileId}/status`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = EmptyBody

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `PATCH /api/items/{itemId}/ebook/{fileId}/status`.
        public init(itemId: String, fileId: String) {
            self.path = "/api/items/\(itemId)/ebook/\(fileId)/status"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateEbookFileStatus``.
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
