//
//  UpdatePassword.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-27.
//

import Foundation
import RagnarNetworking

/// Update the authenticated user's password.
///
/// Starting in server 2.36.0, a successful change destroys other authentication sessions and
/// can rotate the session matched by a refresh token. A refresh cookie takes precedence over
/// the header in session matching. Older servers change the password without rotating sessions.
public struct UpdatePassword: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .patch

        public let path: String = "/api/me/password"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]?

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Update Password Request
        ///
        /// - Parameters:
        ///   - currentPassword: The user's current password. Server 2.26.3+ accepts null for passwordless root.
        ///   - newPassword: The new password. Server 2.26.3+ accepts null to clear the root account's password.
        ///   - refreshToken: Refresh token header for session matching and JSON token delivery on server 2.36.0+.
        public init(
            currentPassword: String?,
            newPassword: String?,
            refreshToken: String? = nil
        ) {
            self.body = Payload(password: currentPassword, newPassword: newPassword)

            if let refreshToken {
                self.headers = ["x-refresh-token": refreshToken]
            } else {
                self.headers = nil
            }
        }
    }

    // MARK: Response

    public struct Response: Decodable, Sendable {

        /// Whether the password was updated.
        public let success: Bool

        /// The replacement tokens for the calling session.
        ///
        /// Nil when the server returned status text, including for a cookie-only rotation,
        /// a change without rotation, or a server older than 2.36.0.
        public let user: RotatedTokens?

        public struct RotatedTokens: Decodable, Sendable {

            /// The new JWT access token. Replaces the token used for bearer authentication.
            public let accessToken: String

            /// The new JWT refresh token. Replaces the token stored for this session.
            public let refreshToken: String

        }

    }

    public enum AudiobookshelfError: Error, Sendable {

        /// The current password was incorrect, or the new password was invalid.
        case badRequest

        /// Guest users cannot change their password.
        case forbidden

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

public extension UpdatePassword.Request {

    struct Payload: RequestBody, Encodable, Sendable {
        let password: String?
        let newPassword: String?

        private enum CodingKeys: String, CodingKey {
            case password
            case newPassword
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(password, forKey: .password)
            try container.encode(newPassword, forKey: .newPassword)
        }
    }
}

// MARK: - Response Decoding

/// Resolves the two 200 bodies `PATCH /api/me/password` can return.
///
/// The server sends rotated tokens as JSON when the request asks for token delivery in the body.
/// Other successful outcomes use the plain-text `OK` response.
extension UpdatePassword.Response: InterfaceResponse {

    public static func decode(
        from data: Data,
        metadata: HTTPResponseSnapshot,
        using decoder: ResponseDecoder
    ) throws -> UpdatePassword.Response {
        if data.isEmpty || data == Data("OK".utf8) {
            return UpdatePassword.Response(success: true, user: nil)
        }

        return try decoder.decode(UpdatePassword.Response.self, from: data)
    }

}
