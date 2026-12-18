import RagnarSocketIO

/// Successfully authenticated the socket. Response to the `auth` client event.
///
/// ``ABSSocketSession`` consumes this event internally to drive its auth state. Subscribe to it
/// directly only when you need `usersOnline`.
public struct InitEvent: SocketEvent {
    public static let name = "init"

    public static let defaultStreamPolicy: SocketStreamPolicy = .latest

    public typealias Schema = CustomResponse
}

extension InitEvent {
    /// Authenticated account identity and optional administrator online-user information.
    public struct CustomResponse: Decodable, Sendable {
        /// The ID of the authenticated user.
        public let userId: String

        /// The username of the authenticated user.
        public let username: String

        /// Users that are currently online. Only sent when the authenticated user is an admin.
        public let usersOnline: [PublicUser]?
    }
}

/// A single log event. Emitted after set_log_listener client event is sent. Cancelable with remove_log_listener client
/// event.
public struct LogEvent: SocketEvent {
    public static let name = "log"

    public static let defaultStreamPolicy: SocketStreamPolicy = .latest

    public typealias Schema = LogEventObject
}

/// A message sent by an admin user.
public struct AdminMessageEvent: SocketEvent {
    public static let name = "admin_message"

    public typealias Schema = String
}

/// Response to ping client event.
public struct PongEvent: SocketEvent {
    public static let name = "pong"

    public typealias Schema = SocketEmptyBody
}

/// A library item entered or left the metadata embedding queue.
///
/// Emitted once per item: with `queued` true when the item is added to the queue, and false when it
/// leaves the queue and starts being processed.
///
/// - Note: The two emissions have different audiences on the server. The `queued` true case goes to
///   admins only; the `queued` false case is broadcast to every connected client.
public struct MetadataEmbedQueueUpdate: SocketEvent {
    public static let name = "metadata_embed_queue_update"

    public typealias Schema = CustomResponse
}

extension MetadataEmbedQueueUpdate {
    /// A library item's metadata-embedding queue membership.
    public struct CustomResponse: Decodable, Sendable {
        /// The ID of the library item whose queue status changed.
        public let libraryItemId: String

        /// Whether the item is now waiting in the queue.
        public let queued: Bool
    }
}

/// A server log entry with source, display timestamp and severity.
public struct LogEventObject: Decodable, Sendable {
    /// Textual severity names emitted by the server logger.
    public enum LogName: String, Decodable, Sendable {
        case trace = "TRACE"
        case debug = "DEBUG"
        case info = "INFO"
        case warn = "WARN"
        case error = "ERROR"
        case fatal = "FATAL"
        case note = "NOTE"
    }

    /// Numeric severity thresholds used by server log listeners.
    public enum LogLevel: Int, Decodable, Sendable {
        case trace = 0
        case debug = 1
        case info = 2
        case warning = 3
        case error = 4
        case fatal = 5
        case note = 6
    }

    /// Required logger source, wire source (2.26.0+).
    public let source: String

    /// Required logger display string, wire timestamp (2.26.0+); not epoch time.
    public let timestamp: String

    /// The log event's message.
    public let message: String

    /// The name of the log level
    public let levelName: LogName

    /// The log event's log level.
    public let level: LogLevel
}
