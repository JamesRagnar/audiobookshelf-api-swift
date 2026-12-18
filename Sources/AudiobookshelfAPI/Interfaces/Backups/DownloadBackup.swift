import Foundation
import RagnarNetworking

/// Downloads a backup file. The server can delegate delivery to a reverse proxy using
/// `X-Accel-Redirect`. A direct 204 response carries no file bytes.
public struct DownloadBackup: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/backups/{backupId}/download`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to download backup.
        ///
        /// - Parameters:
        ///   - backupId: The ID of the backup to download.
        public init(backupId: String) {
            self.path = "/api/backups/\(backupId)/download"
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``DownloadBackup``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
