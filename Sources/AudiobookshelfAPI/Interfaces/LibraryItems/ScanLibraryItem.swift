import Foundation
import RagnarNetworking

/// Scan or rescan a library item.
public struct ScanLibraryItem: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/{itemId}/scan`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to scan library item.
        ///
        /// - Parameter itemId: The ID of the library item to scan.
        public init(itemId: String) {
            self.path = "/api/items/\(itemId)/scan"
        }
    }

    // MARK: - Response

    /// The result reported for the requested item scan.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The scan result reported by the server.
        public let result: String
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``ScanLibraryItem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server could not complete the operation (HTTP 500).
        case internalServerError

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// You do not have access to this library item, or you lack the required permission (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
