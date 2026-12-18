import Foundation
import RagnarNetworking

/// This endpoint logs in a client to the server, returning information about the user and server.
public struct Login: Interface {
    // MARK: - Request

    /// Parameters for `POST /login`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/login"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]?

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to log in.
        ///
        /// - Parameters:
        ///   - username: The username to log in with.
        ///   - password: The password of the user.
        ///   - returnRefreshToken: If true, the server returns the refresh token in the response body.
        ///     Otherwise, it sets a refresh token cookie and returns a null refresh token in the body.
        public init(
            username: String,
            password: String,
            returnRefreshToken: Bool
        ) {
            self.headers = [
                "x-return-tokens": returnRefreshToken.description
            ]

            self.body = Payload(
                username: username,
                password: password
            )
        }
    }

    // MARK: - Response

    /// The authenticated account, initial library selection and server configuration.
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

    /// Endpoint failures reported by ``Login``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Invalid username or password (HTTP 401).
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

extension Login.Request {
    /// The JSON body encoded by ``Login/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let username: String

        let password: String
    }
}
