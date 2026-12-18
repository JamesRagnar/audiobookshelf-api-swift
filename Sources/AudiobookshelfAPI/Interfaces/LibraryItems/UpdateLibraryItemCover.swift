import Foundation
import RagnarNetworking

/// Select a server-local image path as a library item's cover using PATCH.
/// Use `DownloadLibraryItemCoverFromURL` to download a cover from a URL.

public struct UpdateLibraryItemCover: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/items/{itemId}/cover`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Selects a server-local image path using required wire cover (2.26.0+).
        /// On 2.37.0+ it must match a scanned file's normalized metadata.path for this item.
        /// - Parameters:
        ///   - itemId: Required library-item ID.
        ///   - coverPath: Required server-local image path, encoded as cover.

        public init(itemId: String, coverPath: String) {
            self.path = "/api/items/\(itemId)/cover"
            self.body = Payload(url: nil, cover: coverPath)
        }

        /// Legacy PATCH: url is ignored; cover is a server-local image path.
        /// Supplying only url or neither field returns 400.
        @available(*, deprecated, message: "Use init(itemId:coverPath:) or DownloadLibraryItemCoverFromURL.")
        public init(itemId: String, url: String? = nil, cover: String? = nil) {
            self.path = "/api/items/\(itemId)/cover"
            self.body = Payload(url: url, cover: cover)
        }
    }

    // MARK: - Response

    /// The cover-selection acknowledgement and selected artwork path.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Required wire success on 2.26.0+, including an already-selected no-op.
        public let success: Bool

        /// Required selected image path, wire cover (2.26.0+).
        public let cover: String
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateLibraryItemCover``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server could not complete the operation (HTTP 500).
        case internalError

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
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension UpdateLibraryItemCover.Request {
    /// The JSON body encoded by ``UpdateLibraryItemCover/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let url: String?

        let cover: String?
    }
}
