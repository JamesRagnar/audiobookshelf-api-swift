import Foundation
import RagnarNetworking

/// Unlink a user from their OpenID authentication.
public struct UnlinkOpenID: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/users/{userId}/openid-unlink`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to unlink open ID.
        ///
        /// - Parameters:
        ///   - userId: The ID of the user to unlink from OpenID.
        public init(userId: String) {
            self.path = "/api/users/\(userId)/openid-unlink"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``UnlinkOpenID``.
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
