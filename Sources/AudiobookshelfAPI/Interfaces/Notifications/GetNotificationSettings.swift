import Foundation
import RagnarNetworking

/// Get notification settings.
public struct GetNotificationSettings: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/notifications`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/notifications"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/notifications`.
        public init() {}
    }

    // MARK: - Response

    /// Available notification definitions and current server settings.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The available notification events and their variables. Same payload as `GetNotificationData`.
        public let data: GetNotificationData.Response

        /// The configured notification settings.
        public let settings: NotificationSettings
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetNotificationSettings``.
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
