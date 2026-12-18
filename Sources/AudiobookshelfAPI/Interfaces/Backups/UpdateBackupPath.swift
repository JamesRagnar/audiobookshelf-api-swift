import Foundation
import RagnarNetworking

/// Update the backup storage path.
public struct UpdateBackupPath: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/backups/path`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String = "/api/backups/path"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update backup path.
        ///
        /// - Parameters:
        ///   - backupPath: The new file system path for storing backups.
        public init(backupPath: String) {
            self.body = Payload(backupPath: backupPath)
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateBackupPath``.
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

extension UpdateBackupPath.Request {
    /// The JSON body encoded by ``UpdateBackupPath/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let backupPath: String

        private enum CodingKeys: String, CodingKey {
            case backupPath = "path"
        }
    }
}
