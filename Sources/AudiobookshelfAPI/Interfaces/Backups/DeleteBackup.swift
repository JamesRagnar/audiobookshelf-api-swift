import Foundation
import RagnarNetworking

/// Delete a backup.
public struct DeleteBackup: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/backups/{backupId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete backup.
        ///
        /// - Parameter backupId: The ID of the backup to delete.
        public init(backupId: String) {
            self.path = "/api/backups/\(backupId)"
        }
    }

    // MARK: - Response

    /// The result returned by ``DeleteBackup``.
    public typealias Response = BackupsResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteBackup``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
