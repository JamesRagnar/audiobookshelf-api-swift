import RagnarSocketIO

/// A backup was applied to the server.
public struct BackupAppliedEvent: SocketEvent {
    public static let name = "backup_applied"

    public typealias Schema = SocketEmptyBody
}
