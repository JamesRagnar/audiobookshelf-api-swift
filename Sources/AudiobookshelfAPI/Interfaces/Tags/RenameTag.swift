import Foundation
import RagnarNetworking

/// Rename a tag across all library items.
public struct RenameTag: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/tags/rename`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/tags/rename"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to rename tag.
        ///
        /// - Parameters:
        ///   - tag: The current tag name.
        ///   - newTag: The new tag name.
        public init(
            tag: String,
            newTag: String
        ) {
            self.body = Payload(tag: tag, newTag: newTag)
        }
    }

    // MARK: - Response

    /// The number of affected items and whether the rename merged tags.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the rename merged the tag with an existing tag.
        public let tagMerged: Bool

        /// The number of library items changed by the operation.
        public let numItemsUpdated: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``RenameTag``.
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

extension RenameTag.Request {
    /// The JSON body encoded by ``RenameTag/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let tag: String

        let newTag: String
    }
}
