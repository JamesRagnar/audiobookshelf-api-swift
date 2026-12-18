import Foundation
import RagnarNetworking

/// This endpoint returns a library's filter data that can be used for displaying a filter list.
public struct GetLibraryFilterData: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/filterdata`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library filter data.
        ///
        /// - Parameter libraryID: The ID of the library.
        public init(libraryID: String) {
            self.path = "/api/libraries/\(libraryID)/filterdata"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetLibraryFilterData``.
    public typealias Response = LibraryFilterData

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryFilterData``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden

        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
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
