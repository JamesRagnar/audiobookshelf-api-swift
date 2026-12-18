import Foundation
import RagnarNetworking

/// Get notification event definitions and metadata.
public struct GetNotificationData: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/notificationdata`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/notificationdata"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/notificationdata`.
        public init() {}
    }

    // MARK: - Response

    /// Notification event definitions and their template defaults.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The notification events available on the server.
        public let events: [NotificationEvent]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetNotificationData``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Only admins may manage notifications (HTTP 403).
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

extension GetNotificationData {
    /// A notification trigger with template variables and default content.
    public struct NotificationEvent: Decodable, Sendable {
        /// The event identifier used in notification configuration.
        public let name: String

        /// Whether this notification event requires a library selection.
        public let requiresLibrary: Bool

        /// The applicable library media type, when the event restricts it.
        public let libraryMediaType: String?

        /// The event's human-readable description.
        public let description: String

        /// The localization key for the event description.
        public let descriptionKey: String

        /// Template variable names supported by the event.
        public let variables: [String]

        /// The default notification templates for this event.
        public let defaults: NotificationDefaults

        /// Server examples contain both strings and numeric failure counts.
        public let testData: [String: JSONValue]
    }

    /// Default title and message templates for a notification event.
    public struct NotificationDefaults: Decodable, Sendable {
        /// The default notification title template.
        public let title: String

        public let body: String
    }
}
