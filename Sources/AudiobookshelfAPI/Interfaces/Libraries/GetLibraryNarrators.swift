import Foundation
import RagnarNetworking

/// This endpoint returns a library's narrators.
public struct GetLibraryNarrators: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/narrators`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library narrators.
        ///
        /// - Parameter libraryID: The ID of the library.
        public init(
            libraryID: String
        ) {
            self.path = "/api/libraries/\(libraryID)/narrators"
        }
    }

    // MARK: - Response

    /// Narrator names, identifiers and associated book counts.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The narrator names associated with the books.
        public let narrators: [Narrator]
    }

    /// A library narrator and the number of associated books.
    public struct Narrator: Decodable, Sendable, Identifiable {
        /// The server identifier for this narrator.
        public let id: String

        /// The narrator name.
        public let name: String

        /// The number of associated books.
        public let numBooks: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryNarrators``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden

        /// No library exists with the given ID (HTTP 404).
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
