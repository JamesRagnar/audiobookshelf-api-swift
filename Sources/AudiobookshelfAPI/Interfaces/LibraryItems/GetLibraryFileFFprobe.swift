import Foundation
import RagnarNetworking

/// Get FFprobe data for an audio file.
public struct GetLibraryFileFFprobe: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/items/{itemId}/ffprobe/{fileId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/items/{itemId}/ffprobe/{fileId}`.
        public init(itemId: String, fileId: String) {
            self.path = "/api/items/\(itemId)/ffprobe/\(fileId)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetLibraryFileFFprobe``.
    public typealias Response = JSONValue

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryFileFFprobe``.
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
