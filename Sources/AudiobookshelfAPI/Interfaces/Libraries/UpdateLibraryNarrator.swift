import Foundation
import RagnarNetworking

/// Update a narrator's metadata in a library.
///
/// Requires Audiobookshelf v2.36.1 or later for library-scoped behavior. Older supported servers may
/// update matching books in other libraries. Gate this mutation by the full server version or avoid it.
public struct UpdateLibraryNarrator: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/libraries/{libraryId}/narrators/{encodedNarrator}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update library narrator.
        ///
        /// - Parameters:
        ///   - libraryId: The ID of the library.
        ///   - narratorName: The current narrator name.
        ///   - newName: The new narrator name.
        /// - Important: Requires Audiobookshelf v2.36.1 or later for library-scoped behavior. Older supported
        ///   servers may mutate matching narrators in other libraries.
        public init(
            libraryId: String,
            narratorName: String,
            newName: String
        ) {
            let encodedNarrator = Base64URL.encode(narratorName)
            self.path = "/api/libraries/\(libraryId)/narrators/\(encodedNarrator)"
            self.body = Payload(name: newName)
        }
    }

    // MARK: - Response

    /// The number of records affected by narrator replacement.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The number of records changed by narrator replacement.
        public let updated: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateLibraryNarrator``.
    public enum AudiobookshelfError: Error, Sendable {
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
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension UpdateLibraryNarrator.Request {
    /// The JSON body encoded by ``UpdateLibraryNarrator/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let name: String
    }
}
