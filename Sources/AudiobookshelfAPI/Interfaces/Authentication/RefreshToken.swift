import Foundation
import RagnarNetworking

/// Refreshes credentials for an authentication session using its refresh token.
public struct RefreshToken: Interface {
    // MARK: - Request

    /// Parameters for `POST /auth/refresh`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/auth/refresh"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]?

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to refresh token.
        ///
        /// - Parameters:
        ///   - refreshToken: The JWT refresh token. A nonempty header takes precedence over
        ///     the refresh token cookie and requests the refresh token in the response body.
        ///     The server also updates the refresh token cookie on success.
        public init(refreshToken: String) {
            self.headers = [
                "x-refresh-token": refreshToken
            ]
        }
    }

    // MARK: - Response

    /// The refreshed account credentials, initial library selection and server configuration.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The authenticated user.
        public let user: User

        /// The ID of the first library the user can access, or nil if no library is accessible.
        public let userDefaultLibraryID: String?

        /// The server's settings.
        public let serverSettings: ServerSettings

        /// The server's installation source.
        public let source: String

        /// The eReader devices available to the authenticated user.
        public let ereaderDevices: [EReaderDevice]?

        private enum CodingKeys: String, CodingKey {
            case user
            case userDefaultLibraryID = "userDefaultLibraryId"
            case serverSettings
            case source = "Source"
            case ereaderDevices
        }
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``RefreshToken``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The refresh token is missing, invalid, or no longer usable (HTTP 401).
        case unauthorized
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(401, .error(AudiobookshelfError.unauthorized))
        ]
    )
}
