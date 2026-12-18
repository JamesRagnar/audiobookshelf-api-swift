import Foundation
import RagnarNetworking

/// Batch embed metadata into audio files for multiple library items.
public struct BatchEmbedMetadata: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/tools/batch/embed-metadata`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/tools/batch/embed-metadata"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to embed metadata in a batch of items.
        ///
        /// - Parameters:
        ///   - backup: Whether to request backups of the original files.
        ///   - forceEmbedChapters: Whether to force embedding chapter metadata.
        ///   - libraryItemIds: Array of library item IDs to embed metadata for.
        public init(libraryItemIds: [String], backup: Bool? = nil, forceEmbedChapters: Bool? = nil) {
            self.body = Payload(libraryItemIds: libraryItemIds)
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

    /// Endpoint failures reported by ``BatchEmbedMetadata``.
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

extension BatchEmbedMetadata.Request {
    /// The JSON body encoded by ``BatchEmbedMetadata/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemIds: [String]
    }
}
