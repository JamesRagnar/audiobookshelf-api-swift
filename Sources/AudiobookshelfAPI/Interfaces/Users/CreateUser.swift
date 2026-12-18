import Foundation
import RagnarNetworking

/// Create a new user.
public struct CreateUser: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/users`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/users"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// User write on 2.26.0+.
        /// - Parameters:
        ///   - librariesAccessible: Selected library IDs, used when access to all libraries is disabled.
        ///   - isActive: Whether the account is enabled.
        ///   - type: The account role used by server permission checks.
        ///   - password: The account password.
        ///   - username: The account username.
        ///   - email: Optional wire email; nil omits. Omission leaves email null.
        ///   - itemTagsSelected: Optional top-level wire tag list; nil defaults to [];
        ///     [] explicitly clears selection. accessAllTags bypasses this list.
        ///   - permissions: Optional legacy Boolean permissions object.
        ///   - permissionUpdates: Optional Boolean patch; non-nil patch members override legacy values.
        public init(
            username: String,
            password: String,
            type: User.UserType,
            isActive: Bool = true,
            librariesAccessible: [String]? = nil,
            permissions: UserPermissions? = nil,
            email: String? = nil,
            itemTagsSelected: [String]? = nil,
            permissionUpdates: UserPermissionsPatch? = nil
        ) {
            self.body = Payload(
                username: username,
                password: password,
                type: type,
                isActive: isActive,
                librariesAccessible: librariesAccessible,
                permissions: permissions != nil || permissionUpdates != nil
                    ? (permissionUpdates ?? UserPermissionsPatch()).merging(permissions) : nil,
                email: email,
                itemTagsSelected: itemTagsSelected
            )
        }
    }

    // MARK: - Response

    /// The newly created user account.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The newly created user.
        public let user: User
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``CreateUser``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The user could not be saved (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension CreateUser.Request {
    /// The JSON body encoded by ``CreateUser/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let username: String

        let password: String

        let type: User.UserType

        let isActive: Bool

        let librariesAccessible: [String]?

        let permissions: [String: Bool]?

        let email: String?

        let itemTagsSelected: [String]?
    }
}
