import Foundation
import RagnarNetworking

/// Batch scan library items for changes.
public struct BatchScanLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/batch/scan`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/items/batch/scan"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/items/batch/scan`.
        public init(libraryItemIds: [String]) {
            self.body = Payload(libraryItemIds: libraryItemIds)
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchScanLibraryItems``.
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

extension BatchScanLibraryItems.Request {
    /// The JSON body encoded by ``BatchScanLibraryItems/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemIds: [String]
    }
}
