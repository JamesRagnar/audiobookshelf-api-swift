import Foundation
import RagnarNetworking

/// Rename a genre across all library items.
public struct RenameGenre: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/genres/rename`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/genres/rename"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to rename genre.
        ///
        /// - Parameters:
        ///   - genre: The current genre name.
        ///   - newGenre: The new genre name.
        public init(
            genre: String,
            newGenre: String
        ) {
            self.body = Payload(genre: genre, newGenre: newGenre)
        }
    }

    // MARK: - Response

    /// The number of affected items and whether the rename merged genres.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the rename merged the genre with an existing genre.
        public let genreMerged: Bool

        /// The number of library items changed by the operation.
        public let numItemsUpdated: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``RenameGenre``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension RenameGenre.Request {
    /// The JSON body encoded by ``RenameGenre/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let genre: String

        let newGenre: String
    }
}
