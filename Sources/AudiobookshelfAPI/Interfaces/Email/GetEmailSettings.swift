import Foundation
import RagnarNetworking

/// Get email notification settings.
public struct GetEmailSettings: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/emails/settings`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/emails/settings"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/emails/settings`.
        public init() {}
    }

    // MARK: - Response

    /// The result returned by ``GetEmailSettings``.
    public typealias Response = EmailSettingsResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``GetEmailSettings``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// Returned instead of 403 when the user is not an admin (HTTP 404).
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

extension GetEmailSettings {
    /// The server email settings wrapped by the REST response.
    public struct EmailSettingsResponse: Decodable, Sendable, InterfaceResponse {
        /// The current SMTP and ebook-delivery settings.
        public let settings: EmailSettings
    }
}
