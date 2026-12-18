import Foundation
import RagnarNetworking

/// Download multiple library items as a ZIP file.
public struct DownloadMultipleLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryId}/download`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/libraries/{libraryId}/download`.
        public init(libraryId: String, libraryItemIds: [String]) {
            self.path = "/api/libraries/\(libraryId)/download"
            self.queryItems = [URLQueryItem(name: "ids", value: libraryItemIds.joined(separator: ","))]
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``DownloadMultipleLibraryItems``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server could not complete the operation (HTTP 500).
        case internalServerError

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
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
