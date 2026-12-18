import Foundation
import RagnarNetworking

/// Update email notification settings.
public struct UpdateEmailSettings: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/emails/settings`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String = "/api/emails/settings"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update email settings.
        ///
        /// - Parameters:
        ///   - host: SMTP server host.
        ///   - port: SMTP server port.
        ///   - secure: Whether to use secure connection.
        ///   - user: SMTP username.
        ///   - pass: SMTP password.
        ///   - fromAddress: Email address to send from.
        ///   - testAddress: Email address for test messages.
        public init(
            host: String? = nil,
            port: Int? = nil,
            secure: Bool? = nil,
            user: String? = nil,
            pass: String? = nil,
            fromAddress: String? = nil,
            testAddress: String? = nil
        ) {
            self.init(update: Payload(
                host: host.map { .value($0) },
                port: port.map { .value($0) },
                secure: secure,
                user: user.map { .value($0) },
                pass: pass.map { .value($0) },
                fromAddress: fromAddress.map { .value($0) },
                testAddress: testAddress.map { .value($0) }
            ))
        }

        /// Updates selected settings, including values that should be explicitly cleared.
        public init(update: Payload) {
            self.body = update
        }
    }

    // MARK: - Response

    /// The result returned by ``UpdateEmailSettings``.
    public typealias Response = EmailSettingsResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateEmailSettings``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// Returned instead of 403 when the user is not an admin (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension UpdateEmailSettings.Request {
    /// The JSON body encoded by ``UpdateEmailSettings/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let host: NullableUpdate<String>?

        let port: NullableUpdate<Int>?

        let secure: Bool?

        let rejectUnauthorized: Bool?

        let user: NullableUpdate<String>?

        let pass: NullableUpdate<String>?

        let fromAddress: NullableUpdate<String>?

        let testAddress: NullableUpdate<String>?

        /// Omits unchanged settings. Use `.null` to clear a nullable string or reset
        /// the SMTP port to the server default of 465.
        public init(
            host: NullableUpdate<String>? = nil,
            port: NullableUpdate<Int>? = nil,
            secure: Bool? = nil,
            rejectUnauthorized: Bool? = nil,
            user: NullableUpdate<String>? = nil,
            pass: NullableUpdate<String>? = nil,
            fromAddress: NullableUpdate<String>? = nil,
            testAddress: NullableUpdate<String>? = nil
        ) {
            self.host = host
            self.port = port
            self.secure = secure
            self.rejectUnauthorized = rejectUnauthorized
            self.user = user
            self.pass = pass
            self.fromAddress = fromAddress
            self.testAddress = testAddress
        }
    }
}

extension UpdateEmailSettings {
    /// The email settings returned after an update.
    public struct EmailSettingsResponse: Decodable, Sendable, InterfaceResponse {
        /// The current SMTP and ebook-delivery settings.
        public let settings: EmailSettings
    }
}
