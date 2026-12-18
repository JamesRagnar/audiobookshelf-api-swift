import Foundation
import RagnarNetworking

/// Delete a library.
public struct DeleteLibrary: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/libraries/{libraryId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete library.
        ///
        /// - Parameter libraryId: The ID of the library to delete.
        public init(libraryId: String) {
            self.path = "/api/libraries/\(libraryId)"
        }
    }

    // MARK: - Response

    /// The result returned by ``DeleteLibrary``.
    public typealias Response = Library

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteLibrary``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest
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
