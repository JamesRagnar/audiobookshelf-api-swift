/// Available backup archives and the server backup-location configuration.
public struct BackupsResponse: Decodable, Sendable {
    /// The available backup archives.
    public let backups: [Backup]

    /// The backup directory reported by the server.
    public let backupLocation: String?

    /// Whether the backup path is controlled by an environment variable, when reported.
    public let backupPathEnvSet: Bool?
}
