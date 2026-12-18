import Foundation
import RagnarNetworking

/// Get OPML file for library podcasts.
public struct GetLibraryOPML: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryId}/opml`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library OPML.
        ///
        /// - Parameter libraryId: The ID of the library.
        public init(libraryId: String) {
            self.path = "/api/libraries/\(libraryId)/opml"
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryOPML``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden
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
