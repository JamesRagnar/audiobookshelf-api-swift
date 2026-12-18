import Foundation
import RagnarNetworking

/// Get admin-level yearly listening statistics across all users.
public struct GetAdminYearStats: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/stats/year/{year}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve admin year stats.
        ///
        /// - Parameter year: Required year in 2000...9999 (2.26.0+).
        public init(year: Int) {
            self.path = "/api/stats/year/\(year)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetAdminYearStats``.
    public typealias Response = AdminYearStats

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAdminYearStats``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Only admins may read server statistics. Year must be an integer in 2000...9999 (HTTP 400).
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
