import Foundation
import RagnarNetworking

/// This endpoint creates a bookmark for a library item at a specific time.
public struct CreateBookmark: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/me/item/{libraryItemId}/bookmark`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to create bookmark.
        ///
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item to create a bookmark for.
        ///   - time: The time (in seconds) to create the bookmark at.
        ///   - title: The title of the bookmark.
        public init(
            libraryItemId: String,
            time: Double,
            title: String
        ) {
            self.path = "/api/me/item/\(libraryItemId)/bookmark"
            self.body = Payload(time: time, title: title)
        }
    }

    // MARK: - Response

    /// The result returned by ``CreateBookmark``.
    public typealias Response = AudioBookmark

    // MARK: - Errors

    /// Endpoint failures reported by ``CreateBookmark``.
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

extension CreateBookmark.Request {
    /// The JSON body encoded by ``CreateBookmark/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let time: Double

        let title: String
    }
}
