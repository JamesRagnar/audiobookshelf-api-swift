import Foundation
import RagnarNetworking

/// Update chapters for a library item.
public struct UpdateLibraryItemChapters: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/{itemId}/chapters`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/items/{itemId}/chapters`.
        public init(itemId: String, chapters: [BookChapter]) {
            self.path = "/api/items/\(itemId)/chapters"
            self.body = Payload(chapters: chapters)
        }
    }

    // MARK: - Response

    /// The chapter-update acknowledgement and change indicator.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports success for the operation.
        public let success: Bool

        /// Whether the server reports that data changed.
        public let updated: Bool
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateLibraryItemChapters``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server could not complete the operation (HTTP 500).
        case internalServerError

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
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension UpdateLibraryItemChapters.Request {
    /// The JSON body encoded by ``UpdateLibraryItemChapters/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let chapters: [BookChapter]
    }
}
