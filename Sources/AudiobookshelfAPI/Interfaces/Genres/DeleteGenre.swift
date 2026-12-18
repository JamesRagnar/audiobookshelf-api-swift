import Foundation
import RagnarNetworking

/// Delete a genre from all library items.
public struct DeleteGenre: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/genres/{encodedGenre}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete genre.
        ///
        /// - Parameters:
        ///   - genre: The genre name to delete.
        public init(genre: String) {
            let encodedGenre = Base64URL.encode(genre)
            self.path = "/api/genres/\(encodedGenre)"
        }
    }

    // MARK: - Response

    /// The number of items affected by removing the genre.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The number of library items changed by the operation.
        public let numItemsUpdated: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteGenre``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}
