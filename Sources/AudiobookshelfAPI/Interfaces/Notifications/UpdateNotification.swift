import Foundation
import RagnarNetworking

/// Update a notification.
public struct UpdateNotification: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/notifications/{notificationId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update notification.
        ///
        /// - Parameters:
        ///   - notificationId: The ID of the notification to update.
        ///   - libraryId: Optional library ID scope.
        ///   - eventName: The event name.
        ///   - urls: Array of Apprise notification URLs.
        ///   - titleTemplate: Title template with {{variable}} support.
        ///   - bodyTemplate: Body template with {{variable}} support.
        ///   - enabled: Whether the notification is enabled.
        ///   - type: Notification type.
        public init(
            notificationId: String,
            libraryId: String? = nil,
            eventName: String,
            urls: [String],
            titleTemplate: String,
            bodyTemplate: String,
            enabled: Bool,
            type: String? = nil
        ) {
            self.path = "/api/notifications/\(notificationId)"
            self.body = Payload(
                id: notificationId,
                libraryId: libraryId.map { .value($0) },
                eventName: eventName,
                urls: urls,
                titleTemplate: titleTemplate,
                bodyTemplate: bodyTemplate,
                enabled: enabled,
                type: type
            )
        }

        /// Sets or explicitly clears library scope while replacing the other supplied fields.
        public init(
            notificationId: String,
            libraryScope: NullableUpdate<String>,
            eventName: String,
            urls: [String],
            titleTemplate: String,
            bodyTemplate: String,
            enabled: Bool,
            type: String? = nil
        ) {
            self.path = "/api/notifications/\(notificationId)"
            self.body = Payload(
                id: notificationId,
                libraryId: libraryScope,
                eventName: eventName,
                urls: urls,
                titleTemplate: titleTemplate,
                bodyTemplate: bodyTemplate,
                enabled: enabled,
                type: type
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``UpdateNotification``.
    public typealias Response = NotificationSettings

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateNotification``.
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

extension UpdateNotification.Request {
    /// The JSON body encoded by ``UpdateNotification/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let id: String

        let libraryId: NullableUpdate<String>?

        let eventName: String

        let urls: [String]

        let titleTemplate: String

        let bodyTemplate: String

        let enabled: Bool

        let type: String?
    }
}
