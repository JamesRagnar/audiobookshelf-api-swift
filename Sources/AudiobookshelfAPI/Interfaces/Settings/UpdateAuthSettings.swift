import Foundation
import RagnarNetworking

/// Update authentication settings.
/// Note: This endpoint differentiates between omitted fields (no change) and explicit JSON null (clear value).
/// Use `Nullable.null` to send JSON null; use `nil` to omit the field.
/// The server sanitizes `authLoginCustomMessage` HTML. The returned value may differ from the submitted text,
/// and `updated` may be false when the sanitized value equals the stored value.
public struct UpdateAuthSettings: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/auth-settings`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String = "/api/auth-settings"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = AuthSettingsUpdate

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Update Auth Settings Request.
        public init(settings: Body) {
            self.body = settings
        }
    }

    // MARK: - Response

    /// The change indicator and server configuration after an authentication-settings update.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports that data changed.
        public let updated: Bool

        /// The server settings returned by the operation.
        public let serverSettings: ServerSettings
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateAuthSettings``.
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

extension UpdateAuthSettings.Request {
    /// Update payload for `/api/auth-settings`.
    /// Note: This endpoint differentiates between omitted fields (no change) and explicit JSON null (clear value).
    /// Use `Nullable.null` to send JSON null; use `nil` to omit the field.
    public struct AuthSettingsUpdate: RequestBody, Encodable, Sendable {
        /// The custom message displayed on the login form.
        public var authLoginCustomMessage: Nullable<String>?

        /// Enabled authentication methods, such as `local` and `openid`.
        public var authActiveAuthMethods: [String]?

        /// The OpenID Connect issuer URL.
        public var authOpenIDIssuerURL: Nullable<String>?

        /// The OpenID authorization endpoint URL.
        public var authOpenIDAuthorizationURL: Nullable<String>?

        /// The OpenID token endpoint URL.
        public var authOpenIDTokenURL: Nullable<String>?

        /// The OpenID user-info endpoint URL.
        public var authOpenIDUserInfoURL: Nullable<String>?

        /// The URL of the OpenID JSON Web Key Set.
        public var authOpenIDJwksURL: Nullable<String>?

        /// The OpenID logout endpoint URL.
        public var authOpenIDLogoutURL: Nullable<String>?

        /// The OpenID client identifier.
        public var authOpenIDClientID: Nullable<String>?

        /// The OpenID client secret.
        public var authOpenIDClientSecret: Nullable<String>?

        /// The signing algorithm used to verify OpenID tokens.
        public var authOpenIDTokenSigningAlgorithm: Nullable<String>?

        /// The label of the OpenID login button.
        public var authOpenIDButtonText: Nullable<String>?

        /// Whether the login form automatically starts OpenID authentication.
        public var authOpenIDAutoLaunch: Bool?

        /// Whether OpenID authentication may create new accounts.
        public var authOpenIDAutoRegister: Bool?

        /// The account field used to match an OpenID identity to an existing user.
        public var authOpenIDMatchExistingBy: Nullable<String>?

        /// The allowed OpenID redirect URIs for mobile applications.
        public var authOpenIDMobileRedirectURIs: [String]?

        /// The OpenID claim containing group membership.
        public var authOpenIDGroupClaim: Nullable<String>?

        /// The OpenID claim containing advanced permissions.
        public var authOpenIDAdvancedPermsClaim: Nullable<String>?

        /// The server subfolder used when constructing OpenID redirect URLs.
        public var authOpenIDSubfolderForRedirectURLs: Nullable<String>?

        /// Creates a partial authentication-settings update; nil omits a setting and `.null` sends JSON null.
        public init(
            authLoginCustomMessage: Nullable<String>? = nil,
            authActiveAuthMethods: [String]? = nil,
            authOpenIDIssuerURL: Nullable<String>? = nil,
            authOpenIDAuthorizationURL: Nullable<String>? = nil,
            authOpenIDTokenURL: Nullable<String>? = nil,
            authOpenIDUserInfoURL: Nullable<String>? = nil,
            authOpenIDJwksURL: Nullable<String>? = nil,
            authOpenIDLogoutURL: Nullable<String>? = nil,
            authOpenIDClientID: Nullable<String>? = nil,
            authOpenIDClientSecret: Nullable<String>? = nil,
            authOpenIDTokenSigningAlgorithm: Nullable<String>? = nil,
            authOpenIDButtonText: Nullable<String>? = nil,
            authOpenIDAutoLaunch: Bool? = nil,
            authOpenIDAutoRegister: Bool? = nil,
            authOpenIDMatchExistingBy: Nullable<String>? = nil,
            authOpenIDMobileRedirectURIs: [String]? = nil,
            authOpenIDGroupClaim: Nullable<String>? = nil,
            authOpenIDAdvancedPermsClaim: Nullable<String>? = nil,
            authOpenIDSubfolderForRedirectURLs: Nullable<String>? = nil
        ) {
            self.authLoginCustomMessage = authLoginCustomMessage
            self.authActiveAuthMethods = authActiveAuthMethods
            self.authOpenIDIssuerURL = authOpenIDIssuerURL
            self.authOpenIDAuthorizationURL = authOpenIDAuthorizationURL
            self.authOpenIDTokenURL = authOpenIDTokenURL
            self.authOpenIDUserInfoURL = authOpenIDUserInfoURL
            self.authOpenIDJwksURL = authOpenIDJwksURL
            self.authOpenIDLogoutURL = authOpenIDLogoutURL
            self.authOpenIDClientID = authOpenIDClientID
            self.authOpenIDClientSecret = authOpenIDClientSecret
            self.authOpenIDTokenSigningAlgorithm = authOpenIDTokenSigningAlgorithm
            self.authOpenIDButtonText = authOpenIDButtonText
            self.authOpenIDAutoLaunch = authOpenIDAutoLaunch
            self.authOpenIDAutoRegister = authOpenIDAutoRegister
            self.authOpenIDMatchExistingBy = authOpenIDMatchExistingBy
            self.authOpenIDMobileRedirectURIs = authOpenIDMobileRedirectURIs
            self.authOpenIDGroupClaim = authOpenIDGroupClaim
            self.authOpenIDAdvancedPermsClaim = authOpenIDAdvancedPermsClaim
            self.authOpenIDSubfolderForRedirectURLs = authOpenIDSubfolderForRedirectURLs
        }
    }
}
