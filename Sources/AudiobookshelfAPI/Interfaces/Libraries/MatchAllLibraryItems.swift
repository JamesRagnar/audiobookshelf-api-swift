import Foundation
import RagnarNetworking

/// This endpoint matches all items in a library using quick match.
/// Quick match populates empty book details and the cover with the first book result from the library's default
/// metadata provider.
/// Does not overwrite details unless the "Prefer matched metadata" server setting is enabled.
public struct MatchAllLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/matchall`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Match All Library Items
        ///
        /// - Parameter libraryID: The ID of the library.
        public init(libraryID: String) {
            self.path = "/api/libraries/\(libraryID)/matchall"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``MatchAllLibraryItems``.
    public enum AudiobookshelfError: Error, Sendable {
        /// An admin user is required to match library items (HTTP 403).
        case forbidden

        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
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
