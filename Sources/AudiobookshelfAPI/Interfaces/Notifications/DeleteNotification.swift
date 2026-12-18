import Foundation
import RagnarNetworking

/// Delete a notification.
public struct DeleteNotification: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/notifications/{notificationId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete notification.
        ///
        /// - Parameters:
        ///   - notificationId: The ID of the notification to delete.
        public init(notificationId: String) {
            self.path = "/api/notifications/\(notificationId)"
        }
    }

    // MARK: - Response

    /// The result returned by ``DeleteNotification``.
    public typealias Response = NotificationSettings

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteNotification``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Only admins may manage notifications (HTTP 403).
        case forbidden

        /// No notification exists with the given ID (HTTP 404).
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
