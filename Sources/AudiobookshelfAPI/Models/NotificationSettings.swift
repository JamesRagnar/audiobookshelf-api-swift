/// Server notification configuration and the supported delivery mechanisms.
public struct NotificationSettings: Decodable, Sendable {
    /// The Apprise delivery mechanism used for notifications.
    public enum AppriseType: String, Decodable, Sendable {
        case api
    }

    /// The ID of the notification settings.
    public let id: String

    /// The type of Apprise that will be used.
    public let appriseType: AppriseType

    ///  The full URL where the Apprise API to use is located.
    public let appriseApiUrl: String?

    /// The set notifications.
    public let notifications: [Notification]

    /// The maximum number of times a notification fails before being disabled.
    public let maxFailedAttempts: Int

    /// The maximum number of notifications in the notification queue before events are ignored.
    public let maxNotificationQueue: Int

    /// Read-only wire notificationDelay, milliseconds between pushes (2.26.0+).
    /// UpdateNotificationSettings ignores writes to this field.
    public let notificationDelay: Int
}
