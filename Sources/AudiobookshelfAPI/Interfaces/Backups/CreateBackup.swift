import Foundation
import RagnarNetworking

/// Create a new backup.
public struct CreateBackup: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/backups`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/backups"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/backups`.
        public init() {}
    }

    // MARK: - Response

    /// The result returned by ``CreateBackup``.
    public typealias Response = BackupsResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``CreateBackup``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}
