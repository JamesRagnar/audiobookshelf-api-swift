import Foundation
import RagnarNetworking

/// Update server settings.
public struct UpdateServerSettings: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/settings`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String = "/api/settings"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = ServerSettingsUpdate

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Update Server Settings Request.
        public init(settings: Body) {
            self.body = settings
        }
    }

    // MARK: - Response

    /// The server configuration returned after applying settings.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The server settings returned by the operation.
        public let serverSettings: ServerSettings
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateServerSettings``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension UpdateServerSettings.Request {
    /// Update payload for `/api/settings`.
    public struct ServerSettingsUpdate: RequestBody, Encodable, Sendable {
        /// A cron expression or an explicit disabled schedule.
        public enum ScheduleValue: Encodable, Sendable, Equatable {
            /// Enables the schedule using the supplied cron expression.
            case cron(String)

            /// Disables the schedule using the server's wire representation.
            case disabled

            public func encode(to encoder: Encoder) throws {
                var container = encoder.singleValueContainer()
                switch self {
                case .cron(let value):
                    try container.encode(value)

                case .disabled:
                    try container.encode(false)
                }
            }
        }

        /// Whether the scanner extracts subtitles from titles.
        public var scannerParseSubtitle: Bool?

        /// Whether scanning searches for missing covers.
        public var scannerFindCovers: Bool?

        /// The cover provider used by the scanner.
        public var scannerCoverProvider: String?

        /// Whether matched metadata takes precedence over existing metadata.
        public var scannerPreferMatchedMetadata: Bool?

        /// Whether filesystem watching is disabled server-wide.
        public var scannerDisableWatcher: Bool?

        /// Whether covers are stored alongside library-item files.
        public var storeCoverWithItem: Bool?

        /// Whether metadata is stored alongside library-item files.
        public var storeMetadataWithItem: Bool?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var metadataFileFormat: String?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var rateLimitLoginRequests: Int?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var rateLimitLoginWindow: Int?

        /// Whether the web client may be embedded in an iframe.
        public var allowIframe: Bool?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var backupPath: String?

        /// The backup cron schedule, or `.disabled` to disable scheduled backups.
        public var backupSchedule: ScheduleValue?

        /// The number of backup archives to retain.
        public var backupsToKeep: Int?

        /// The maximum backup size, in gigabytes; fractional values are preserved.
        public var maxBackupSize: Double?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var loggerDailyLogsToKeep: Int?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var loggerScannerLogsToKeep: Int?

        /// The server's numeric home-bookshelf view setting.
        public var homeBookshelfView: Int?

        /// The server's numeric library-bookshelf view setting.
        public var bookshelfView: Int?

        /// Legacy setting supported by Audiobookshelf before v2.36.1.
        /// Audiobookshelf v2.36.1 and later ignore this value; it remains encoded for older supported servers.
        public var podcastEpisodeSchedule: String?

        /// Whether title sorting ignores configured prefixes.
        public var sortingIgnorePrefix: Bool?

        /// Whether Chromecast support is enabled.
        public var chromecastEnabled: Bool?

        /// The server's date display format.
        public var dateFormat: String?

        /// The server's time display format.
        public var timeFormat: String?

        /// The metadata language.
        public var language: String?

        /// Origins permitted by the server's cross-origin configuration.
        public var allowedOrigins: [String]?

        /// The numeric server logging threshold.
        public var logLevel: Int?

        private enum CodingKeys: String, CodingKey {
            case scannerParseSubtitle
            case scannerFindCovers
            case scannerCoverProvider
            case scannerPreferMatchedMetadata
            case scannerDisableWatcher
            case storeCoverWithItem
            case storeMetadataWithItem
            case metadataFileFormat
            case rateLimitLoginRequests
            case rateLimitLoginWindow
            case allowIframe
            case backupPath
            case backupSchedule
            case backupsToKeep
            case maxBackupSize
            case loggerDailyLogsToKeep
            case loggerScannerLogsToKeep
            case homeBookshelfView
            case bookshelfView
            case podcastEpisodeSchedule
            case sortingIgnorePrefix
            case chromecastEnabled
            case dateFormat
            case timeFormat
            case language
            case allowedOrigins
            case logLevel
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encodeIfPresent(scannerParseSubtitle, forKey: .scannerParseSubtitle)
            try container.encodeIfPresent(scannerFindCovers, forKey: .scannerFindCovers)
            try container.encodeIfPresent(scannerCoverProvider, forKey: .scannerCoverProvider)
            try container.encodeIfPresent(scannerPreferMatchedMetadata, forKey: .scannerPreferMatchedMetadata)
            try container.encodeIfPresent(scannerDisableWatcher, forKey: .scannerDisableWatcher)
            try container.encodeIfPresent(storeCoverWithItem, forKey: .storeCoverWithItem)
            try container.encodeIfPresent(storeMetadataWithItem, forKey: .storeMetadataWithItem)
            try container.encodeIfPresent(metadataFileFormat, forKey: .metadataFileFormat)
            try container.encodeIfPresent(rateLimitLoginRequests, forKey: .rateLimitLoginRequests)
            try container.encodeIfPresent(rateLimitLoginWindow, forKey: .rateLimitLoginWindow)
            try container.encodeIfPresent(allowIframe, forKey: .allowIframe)
            try container.encodeIfPresent(backupPath, forKey: .backupPath)
            try container.encodeIfPresent(backupSchedule, forKey: .backupSchedule)
            try container.encodeIfPresent(backupsToKeep, forKey: .backupsToKeep)
            try container.encodeIfPresent(maxBackupSize, forKey: .maxBackupSize)
            try container.encodeIfPresent(loggerDailyLogsToKeep, forKey: .loggerDailyLogsToKeep)
            try container.encodeIfPresent(loggerScannerLogsToKeep, forKey: .loggerScannerLogsToKeep)
            try container.encodeIfPresent(homeBookshelfView, forKey: .homeBookshelfView)
            try container.encodeIfPresent(bookshelfView, forKey: .bookshelfView)
            try container.encodeIfPresent(podcastEpisodeSchedule, forKey: .podcastEpisodeSchedule)
            try container.encodeIfPresent(sortingIgnorePrefix, forKey: .sortingIgnorePrefix)
            try container.encodeIfPresent(chromecastEnabled, forKey: .chromecastEnabled)
            try container.encodeIfPresent(dateFormat, forKey: .dateFormat)
            try container.encodeIfPresent(timeFormat, forKey: .timeFormat)
            try container.encodeIfPresent(language, forKey: .language)
            try container.encodeIfPresent(allowedOrigins, forKey: .allowedOrigins)
            try container.encodeIfPresent(logLevel, forKey: .logLevel)
        }

        /// Creates a partial server-settings update, preserving explicit false, zero and empty values.
        public init(
            scannerParseSubtitle: Bool? = nil,
            scannerFindCovers: Bool? = nil,
            scannerCoverProvider: String? = nil,
            scannerPreferMatchedMetadata: Bool? = nil,
            scannerDisableWatcher: Bool? = nil,
            storeCoverWithItem: Bool? = nil,
            storeMetadataWithItem: Bool? = nil,
            metadataFileFormat: String? = nil,
            rateLimitLoginRequests: Int? = nil,
            rateLimitLoginWindow: Int? = nil,
            allowIframe: Bool? = nil,
            backupPath: String? = nil,
            backupSchedule: ScheduleValue? = nil,
            backupsToKeep: Int? = nil,
            maxBackupSize: Double? = nil,
            loggerDailyLogsToKeep: Int? = nil,
            loggerScannerLogsToKeep: Int? = nil,
            homeBookshelfView: Int? = nil,
            bookshelfView: Int? = nil,
            podcastEpisodeSchedule: String? = nil,
            sortingIgnorePrefix: Bool? = nil,
            chromecastEnabled: Bool? = nil,
            dateFormat: String? = nil,
            timeFormat: String? = nil,
            language: String? = nil,
            allowedOrigins: [String]? = nil,
            logLevel: Int? = nil
        ) {
            self.scannerParseSubtitle = scannerParseSubtitle
            self.scannerFindCovers = scannerFindCovers
            self.scannerCoverProvider = scannerCoverProvider
            self.scannerPreferMatchedMetadata = scannerPreferMatchedMetadata
            self.scannerDisableWatcher = scannerDisableWatcher
            self.storeCoverWithItem = storeCoverWithItem
            self.storeMetadataWithItem = storeMetadataWithItem
            self.metadataFileFormat = metadataFileFormat
            self.rateLimitLoginRequests = rateLimitLoginRequests
            self.rateLimitLoginWindow = rateLimitLoginWindow
            self.allowIframe = allowIframe
            self.backupPath = backupPath
            self.backupSchedule = backupSchedule
            self.backupsToKeep = backupsToKeep
            self.maxBackupSize = maxBackupSize
            self.loggerDailyLogsToKeep = loggerDailyLogsToKeep
            self.loggerScannerLogsToKeep = loggerScannerLogsToKeep
            self.homeBookshelfView = homeBookshelfView
            self.bookshelfView = bookshelfView
            self.podcastEpisodeSchedule = podcastEpisodeSchedule
            self.sortingIgnorePrefix = sortingIgnorePrefix
            self.chromecastEnabled = chromecastEnabled
            self.dateFormat = dateFormat
            self.timeFormat = timeFormat
            self.language = language
            self.allowedOrigins = allowedOrigins
            self.logLevel = logLevel
        }
    }
}
