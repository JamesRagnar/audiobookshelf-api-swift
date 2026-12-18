import Foundation
import RagnarNetworking

/// Read the raw library file bytes.
/// A direct server X-Accel response is HTTP 204; a configured proxy serves its redirected bytes.
public struct GetLibraryFile: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/items/{itemId}/file/{fileId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/items/{itemId}/file/{fileId}`.
        public init(itemId: String, fileId: String) {
            self.path = "/api/items/\(itemId)/file/\(fileId)"
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryFile``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
