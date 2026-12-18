import Foundation
import RagnarNetworking

/// Get authentication settings.
public struct GetAuthSettings: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/auth-settings`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/auth-settings"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/auth-settings`.
        public init() {}
    }

    // MARK: - Response

    /// Local login and OpenID configuration returned to an administrator.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The custom message displayed on the login form.
        public let authLoginCustomMessage: String?

        /// Enabled authentication methods, such as `local` and `openid`.
        public let authActiveAuthMethods: [String]

        /// The OpenID Connect issuer URL.
        public let authOpenIDIssuerURL: String?

        /// The OpenID authorization endpoint URL.
        public let authOpenIDAuthorizationURL: String?

        /// The OpenID token endpoint URL.
        public let authOpenIDTokenURL: String?

        /// The OpenID user-info endpoint URL.
        public let authOpenIDUserInfoURL: String?

        /// The URL of the OpenID JSON Web Key Set.
        public let authOpenIDJwksURL: String?

        /// The OpenID logout endpoint URL.
        public let authOpenIDLogoutURL: String?

        /// The signing algorithm used to verify OpenID tokens.
        public let authOpenIDTokenSigningAlgorithm: String

        /// The label of the OpenID login button.
        public let authOpenIDButtonText: String

        /// Whether the login form automatically starts OpenID authentication.
        public let authOpenIDAutoLaunch: Bool

        /// Whether OpenID authentication may create new accounts.
        public let authOpenIDAutoRegister: Bool

        /// The account field used to match an OpenID identity to an existing user.
        public let authOpenIDMatchExistingBy: String?

        /// The server subfolder used when constructing OpenID redirect URLs.
        public let authOpenIDSubfolderForRedirectURLs: String?

        /// The OpenID client identifier.
        public let authOpenIDClientID: String?

        /// The OpenID client secret.
        public let authOpenIDClientSecret: String?

        /// The allowed OpenID redirect URIs for mobile applications.
        public let authOpenIDMobileRedirectURIs: [String]?

        /// The OpenID claim containing group membership.
        public let authOpenIDGroupClaim: String?

        /// The OpenID claim containing advanced permissions.
        public let authOpenIDAdvancedPermsClaim: String?

        /// The sample permissions document as a JSON string.
        public let authOpenIDSamplePermissions: String

        private enum CodingKeys: String, CodingKey {
            case authLoginCustomMessage
            case authActiveAuthMethods
            case authOpenIDIssuerURL
            case authOpenIDAuthorizationURL
            case authOpenIDTokenURL
            case authOpenIDUserInfoURL
            case authOpenIDJwksURL
            case authOpenIDLogoutURL
            case authOpenIDTokenSigningAlgorithm
            case authOpenIDButtonText
            case authOpenIDAutoLaunch
            case authOpenIDAutoRegister
            case authOpenIDMatchExistingBy
            case authOpenIDSubfolderForRedirectURLs
            case authOpenIDClientID
            case authOpenIDClientSecret
            case authOpenIDMobileRedirectURIs
            case authOpenIDGroupClaim
            case authOpenIDAdvancedPermsClaim
            case authOpenIDSamplePermissions
        }

        /// Decodes legacy deployments that omit or return null for the two nonoptional string fields while
        /// preserving the existing public API. Incompatible value types still fail decoding.
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            authLoginCustomMessage = try container.decodeIfPresent(String.self, forKey: .authLoginCustomMessage)
            authActiveAuthMethods = try container.decode([String].self, forKey: .authActiveAuthMethods)
            authOpenIDIssuerURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDIssuerURL)
            authOpenIDAuthorizationURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDAuthorizationURL)
            authOpenIDTokenURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDTokenURL)
            authOpenIDUserInfoURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDUserInfoURL)
            authOpenIDJwksURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDJwksURL)
            authOpenIDLogoutURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDLogoutURL)
            authOpenIDTokenSigningAlgorithm =
                try container.decodeIfPresent(String.self, forKey: .authOpenIDTokenSigningAlgorithm) ?? ""
            authOpenIDButtonText = try container.decodeIfPresent(String.self, forKey: .authOpenIDButtonText) ?? ""
            authOpenIDAutoLaunch = try container.decode(Bool.self, forKey: .authOpenIDAutoLaunch)
            authOpenIDAutoRegister = try container.decode(Bool.self, forKey: .authOpenIDAutoRegister)
            authOpenIDMatchExistingBy = try container.decodeIfPresent(String.self, forKey: .authOpenIDMatchExistingBy)
            authOpenIDSubfolderForRedirectURLs = try container.decodeIfPresent(
                String.self,
                forKey: .authOpenIDSubfolderForRedirectURLs
            )
            authOpenIDClientID = try container.decodeIfPresent(String.self, forKey: .authOpenIDClientID)
            authOpenIDClientSecret = try container.decodeIfPresent(String.self, forKey: .authOpenIDClientSecret)
            authOpenIDMobileRedirectURIs = try container.decodeIfPresent(
                [String].self,
                forKey: .authOpenIDMobileRedirectURIs
            )
            authOpenIDGroupClaim = try container.decodeIfPresent(String.self, forKey: .authOpenIDGroupClaim)
            authOpenIDAdvancedPermsClaim = try container.decodeIfPresent(
                String.self,
                forKey: .authOpenIDAdvancedPermsClaim
            )
            authOpenIDSamplePermissions = try container.decode(String.self, forKey: .authOpenIDSamplePermissions)
        }
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAuthSettings``.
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
