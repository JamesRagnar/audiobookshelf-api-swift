import Foundation
import RagnarNetworking

/// Manually trigger watcher events for file system changes.
public struct UpdateWatcher: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/watcher/update`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/watcher/update"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update watcher.
        ///
        /// - Parameters:
        ///   - libraryId: The ID of the library.
        ///   - path: The file path that changed.
        ///   - type: The type of change ("add", "unlink", or "rename").
        ///   - oldPath: The old path (required only for "rename" type).
        public init(
            libraryId: String,
            path: String,
            type: String,
            oldPath: String? = nil
        ) {
            self.body = Payload(
                libraryId: libraryId,
                path: path,
                type: type,
                oldPath: oldPath
            )
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateWatcher``.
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

extension UpdateWatcher.Request {
    /// The JSON body encoded by ``UpdateWatcher/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryId: String

        let path: String

        let type: String

        let oldPath: String?
    }
}
