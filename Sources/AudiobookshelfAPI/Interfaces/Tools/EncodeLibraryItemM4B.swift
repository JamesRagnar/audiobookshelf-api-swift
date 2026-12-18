import Foundation
import RagnarNetworking

/// Encode an audiobook to M4B format.
public struct EncodeLibraryItemM4B: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/tools/item/{itemId}/encode-m4b`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        /// Retained for source compatibility; server options are read from the query.
        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/tools/item/{itemId}/encode-m4b`.
        public init(
            itemId: String,
            bitrate: String? = nil,
            codec: String? = nil,
            channels: Int? = nil
        ) {
            self.path = "/api/tools/item/\(itemId)/encode-m4b"
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("bitrate", bitrate)
            queryItems.appendIfPresent("codec", codec)
            queryItems.appendIfPresent("channels", channels?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
            self.body = Payload(
                bitrate: bitrate,
                codec: codec,
                channels: channels
            )
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``EncodeLibraryItemM4B``.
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

extension EncodeLibraryItemM4B.Request {
    /// The JSON body encoded by ``EncodeLibraryItemM4B/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let bitrate: String?

        let codec: String?

        let channels: Int?
    }
}
