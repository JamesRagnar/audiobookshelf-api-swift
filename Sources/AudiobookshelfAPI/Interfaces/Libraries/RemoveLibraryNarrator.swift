import Foundation
import RagnarNetworking

/// Remove a narrator from a library.
///
/// Requires Audiobookshelf v2.36.1 or later for library-scoped behavior. Older supported servers may
/// update matching books in other libraries. Gate this mutation by the full server version or avoid it.
public struct RemoveLibraryNarrator: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/libraries/{libraryId}/narrators/{encodedNarrator}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove library narrator.
        ///
        /// - Parameters:
        ///   - libraryId: The ID of the library.
        ///   - narratorName: The narrator name to remove.
        /// - Important: Requires Audiobookshelf v2.36.1 or later for library-scoped behavior. Older supported
        ///   servers may mutate matching narrators in other libraries.
        public init(libraryId: String, narratorName: String) {
            let encodedNarrator = Base64URL.encode(narratorName)
            self.path = "/api/libraries/\(libraryId)/narrators/\(encodedNarrator)"
        }
    }

    // MARK: - Response

    /// The number of records affected by narrator removal.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The number of records changed by narrator removal.
        public let updated: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``RemoveLibraryNarrator``.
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
