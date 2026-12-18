import Foundation
import RagnarNetworking

/// This endpoint reports the server's initialization status.
public struct CheckServerStatus: Interface {
    // MARK: - Request

    /// Parameters for `GET /status`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/status"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to check server status.
        public init() {}
    }

    // MARK: - Response

    /// Server version, initialization state and available login methods.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The application name (always "audiobookshelf").
        public let app: String

        /// The server's semver version string (e.g. "2.33.0").
        public let serverVersion: String

        /// Whether the server has been initialized.
        public let isInit: Bool

        /// The server's default language.
        public let language: String

        /// Active authentication methods (e.g. ["local"], ["local", "openid"]).
        public let authMethods: [String]

        /// Additional form-level auth configuration supplied by the server.
        /// Present throughout the maintained server range. Missing or null decodes as nil.
        public let authFormData: AuthFormData?

        /// The server's config path. Will only exist if `isInit` is false.
        public let configPath: String?

        /// The server's metadata path. Will only exist if `isInit` is false.
        public let metadataPath: String?

        private enum CodingKeys: String, CodingKey {
            case app
            case serverVersion
            case isInit
            case language
            case authMethods
            case authFormData
            case configPath = "ConfigPath"
            case metadataPath = "MetadataPath"
        }
    }

    // MARK: - AuthFormData

    /// Login-form configuration, including conditional OpenID controls.
    public struct AuthFormData: Decodable, Sendable {
        /// The login message. Unset values are null before 2.33.0 and normally empty thereafter.
        public let authLoginCustomMessage: String?

        /// The OpenID button label. Omitted when OpenID is disabled; it may also be explicitly null.
        public let authOpenIDButtonText: String?

        /// Whether OpenID launches automatically. Omitted when OpenID is disabled.
        public let authOpenIDAutoLaunch: Bool?
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
