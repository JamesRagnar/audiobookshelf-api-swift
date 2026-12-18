import Foundation
import RagnarNetworking

/// Downloads and selects cover artwork from a URL on 2.26.0+.
public struct DownloadLibraryItemCoverFromURL: Interface {
    /// Parameters for `POST /api/items/{itemId}/cover`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Payload

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a URL cover download.
        /// - Parameters:
        ///   - itemId: Required library-item ID.
        ///   - url: Required image URL, encoded as wire url.
        public init(itemId: String, url: String) {
            self.path = "/api/items/\(itemId)/cover"
            self.body = Payload(url: url)
        }

        /// The JSON body encoded by ``DownloadLibraryItemCoverFromURL/Request``.
        public struct Payload: RequestBody, Encodable, Sendable {
            /// Required image URL.
            public let url: String

            /// Creates the cover-download body with the image source URL.
            public init(url: String) { self.url = url }
        }
    }

    /// The result returned by ``DownloadLibraryItemCoverFromURL``.
    public typealias Response = UploadLibraryItemCover.Response

    // MARK: - Errors

    /// Endpoint failures reported by ``DownloadLibraryItemCoverFromURL``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalError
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
