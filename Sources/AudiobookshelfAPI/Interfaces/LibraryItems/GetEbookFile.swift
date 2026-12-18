import Foundation
import RagnarNetworking

/// Get ebook file for reading.
public struct GetEbookFile: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/items/{libraryItemId}/ebook/{fileId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve ebook file.
        ///
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item.
        ///   - fileId: The server file inode. Omit to select the current primary ebook;
        ///     supply to select a specific ebook, including a supplementary file.
        public init(libraryItemId: String, fileId: String? = nil) {
            if let fileId = fileId {
                self.path = "/api/items/\(libraryItemId)/ebook/\(fileId)"
            } else {
                self.path = "/api/items/\(libraryItemId)/ebook"
            }
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``GetEbookFile``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server could not complete the operation (HTTP 500).
        case internalServerError

        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// You do not have access to this library item, or you lack the required permission (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
