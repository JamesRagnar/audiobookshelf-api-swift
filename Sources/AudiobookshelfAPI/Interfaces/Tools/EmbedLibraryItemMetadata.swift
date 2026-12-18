import Foundation
import RagnarNetworking

/// Embed metadata in audio files for a library item.
public struct EmbedLibraryItemMetadata: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/tools/item/{itemId}/embed-metadata`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/tools/item/{itemId}/embed-metadata`.
        public init(
            itemId: String,
            backup: Bool? = nil,
            forceEmbedChapters: Bool? = nil
        ) {
            self.path = "/api/tools/item/\(itemId)/embed-metadata"
            self.body = Payload(backup: backup)
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("backup", backup.map { $0 ? "1" : "0" })
            queryItems.appendIfPresent("forceEmbedChapters", forceEmbedChapters.map { $0 ? "1" : "0" })
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``EmbedLibraryItemMetadata``.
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

extension EmbedLibraryItemMetadata.Request {
    /// The JSON body encoded by ``EmbedLibraryItemMetadata/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let backup: Bool?
    }
}
