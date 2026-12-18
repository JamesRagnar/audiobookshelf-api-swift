import Foundation
import RagnarNetworking

/// Cancel an in-progress M4B encoding task.
public struct CancelM4BEncode: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/tools/item/{itemId}/encode-m4b`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to cancel M4B encoding.
        ///
        /// - Parameters:
        ///   - itemId: The ID of the library item being encoded.
        public init(itemId: String) {
            self.path = "/api/tools/item/\(itemId)/encode-m4b"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``CancelM4BEncode``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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
