//
//  ServerSettings.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-18.
//

public struct ServerSettings {

    /// The ID of the server settings.
    public let id: String

    /// Whether the scanner will attempt to find a cover if your audiobook does not have an embedded cover or a cover
    /// image inside the folder. Note: This will extend scan time.
    public let scannerFindCovers: Bool

    /// If scannerFindCovers is true, which metadata provider to use. See Metadata Providers for options.
    public let scannerCoverProvider: String

    /// Whether to extract subtitles from audiobook folder names. Subtitles must be separated by -, i.e.
    /// /audiobooks/Book Title - A Subtitle Here/ has the subtitle A Subtitle Here.
    public let scannerParseSubtitle: Bool

    /// Whether matched data will override item details when using Quick Match. By default, Quick Match will only fill
    /// in missing details.
    public let scannerPreferMatchedMetadata: Bool

    /// Whether to disable the automatic adding/updating of items when file changes are detected. Requires server
    /// restart for changes to take effect.
    public let scannerDisableWatcher: Bool

    /// Whether to store covers in the library item's folder. By default, covers are stored in /metadata/items. Only one
    /// file named cover will be kept.
    public let storeCoverWithItem: Bool

    /// Whether to store metadata files in the library item's folder. By default, metadata files are stored in
    /// /metadata/items. Uses the .json file extension.
    public let storeMetadataWithItem: Bool

    /// Supported servers normalize this persisted setting to `json`.
    public let metadataFileFormat: String

    /// The configured backup path. Read-only through `/api/settings` on newer servers.
    public let backupPath: String?

    /// The maximum number of login requests per rateLimitLoginWindow.
    public let rateLimitLoginRequests: Int

    /// The length (in ms) of each login rate limit window.
    public let rateLimitLoginWindow: Int

    /// The active authentication methods enabled on the server.
    public let authActiveAuthMethods: [String]?

    /// Custom message displayed on the login page.
    public let authLoginCustomMessage: String?

    /// OpenID Connect issuer URL.
    public let authOpenIDIssuerURL: String?

    /// OpenID Connect authorization URL.
    public let authOpenIDAuthorizationURL: String?

    /// OpenID Connect token URL.
    public let authOpenIDTokenURL: String?

    /// OpenID Connect user info URL.
    public let authOpenIDUserInfoURL: String?

    /// OpenID Connect JWKS URL.
    public let authOpenIDJwksURL: String?

    /// OpenID Connect logout URL.
    public let authOpenIDLogoutURL: String?

    /// Token signing algorithm for OpenID Connect (e.g., RS256).
    public let authOpenIDTokenSigningAlgorithm: String?

    /// OpenID Connect button text.
    public let authOpenIDButtonText: String?

    /// Whether OpenID authentication should auto-launch.
    public let authOpenIDAutoLaunch: Bool?

    /// Whether OpenID should auto-register new users.
    public let authOpenIDAutoRegister: Bool?

    /// Field to match existing users by for OpenID authentication.
    public let authOpenIDMatchExistingBy: String?

    /// The cron expression for when to do automatic backups.
    public let backupSchedule: String?

    /// Legacy backup retention field, omitted by maintained server serializers.
    public let backupMaxKeepDays: Int?

    /// The number of backups to keep.
    public let backupsToKeep: Int

    /// The maximum backup size in decimal GB, including fractional values; zero disables the limit.
    public let maxBackupSize: Double

    /// The number of daily logs to keep.
    public let loggerDailyLogsToKeep: Int

    /// The number of scanner logs to keep.
    public let loggerScannerLogsToKeep: Int

    /// Whether the home page should use a skeuomorphic design with wooden shelves.
    public let homeBookshelfView: Int

    /// Whether other bookshelf pages should use a skeuomorphic design with wooden shelves.
    public let bookshelfView: Int

    /// The cron expression for automatic podcast episode checks (e.g., "0 * * * *" for hourly).
    public let podcastEpisodeSchedule: String?

    /// Whether to ignore prefixes when sorting. For example, for the prefix the, the book title The Book Title would
    /// sort as Book Title, The.
    public let sortingIgnorePrefix: Bool

    /// If sortingIgnorePrefix is true, what prefixes to ignore.
    public let sortingPrefixes: [String]

    /// Whether to enable streaming to Chromecast devices.
    public let chromecastEnabled: Bool

    /// What date format to use. Options are MM/dd/yyyy, dd/MM/yyyy, dd.MM.yyyy, yyyy-MM-dd, MMM do, yyyy, MMMM do,
    /// yyyy, dd MMM yyyy, or dd MMMM yyyy.
    public let dateFormat: String

    /// What time format to use. Options are HH:mm (24-hour) and h:mma (am/pm).
    public let timeFormat: String

    /// The default server language.
    public let language: String

    /// Allowed CORS origins for the server.
    public let allowedOrigins: [String]?

    /// What log level the server should use when logging. 1 for debug, 2 for info, or 3 for warnings.
    public let logLevel: Int

    /// The server's version.
    public let version: String

    /// The server's build number.
    public let buildNumber: String?

    /// Whether to allow the server to be embedded in an iframe.
    public let allowIframe: Bool?

    /// Subfolder for OpenID redirect URLs (empty string or path). Undefined when not configured.
    public let authOpenIDSubfolderForRedirectURLs: String?

    /// The IANA time zone name of the server host, for example `America/New_York`.
    ///
    /// The server derives this from its host environment rather than from stored settings, so it is
    /// read-only and cannot be updated through `UpdateServerSettings`. Cron schedules such as
    /// `backupSchedule` and `podcastEpisodeSchedule` are evaluated in this zone.
    /// - Note: Requires server `>= 2.36.0`. Null on older servers.
    public let timeZone: String?

}

extension ServerSettings: Decodable {

    enum CodingKeys: String, CodingKey {
        case id
        case scannerFindCovers
        case scannerCoverProvider
        case scannerParseSubtitle
        case scannerPreferMatchedMetadata
        case scannerDisableWatcher
        case storeCoverWithItem
        case storeMetadataWithItem
        case metadataFileFormat
        case backupPath
        case rateLimitLoginRequests
        case rateLimitLoginWindow
        case authActiveAuthMethods
        case authLoginCustomMessage
        case authOpenIDIssuerURL
        case authOpenIDAuthorizationURL
        case authOpenIDTokenURL
        case authOpenIDUserInfoURL
        case authOpenIDJwksURL
        case authOpenIDLogoutURL
        case authOpenIDTokenSigningAlgorithm
        case authOpenIDButtonText
        case authOpenIDAutoLaunch
        case authOpenIDAutoRegister
        case authOpenIDMatchExistingBy
        case backupSchedule
        case backupMaxKeepDays
        case backupsToKeep
        case maxBackupSize
        case loggerDailyLogsToKeep
        case loggerScannerLogsToKeep
        case homeBookshelfView
        case bookshelfView
        case podcastEpisodeSchedule
        case sortingIgnorePrefix
        case sortingPrefixes
        case chromecastEnabled
        case dateFormat
        case timeFormat
        case language
        case allowedOrigins
        case logLevel
        case version
        case buildNumber
        case allowIframe
        case authOpenIDSubfolderForRedirectURLs
        case timeZone
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        scannerFindCovers = try container.decode(Bool.self, forKey: .scannerFindCovers)
        scannerCoverProvider = try container.decode(String.self, forKey: .scannerCoverProvider)
        scannerParseSubtitle = try container.decode(Bool.self, forKey: .scannerParseSubtitle)
        scannerPreferMatchedMetadata = try container.decode(Bool.self, forKey: .scannerPreferMatchedMetadata)
        scannerDisableWatcher = try container.decode(Bool.self, forKey: .scannerDisableWatcher)
        storeCoverWithItem = try container.decode(Bool.self, forKey: .storeCoverWithItem)
        storeMetadataWithItem = try container.decode(Bool.self, forKey: .storeMetadataWithItem)
        metadataFileFormat = try container.decode(String.self, forKey: .metadataFileFormat)
        backupPath = try container.decodeIfPresent(String.self, forKey: .backupPath)
        rateLimitLoginRequests = try container.decode(Int.self, forKey: .rateLimitLoginRequests)
        rateLimitLoginWindow = try container.decode(Int.self, forKey: .rateLimitLoginWindow)
        authActiveAuthMethods = try container.decodeIfPresent([String].self, forKey: .authActiveAuthMethods)
        authLoginCustomMessage = try container.decodeIfPresent(String.self, forKey: .authLoginCustomMessage)
        authOpenIDIssuerURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDIssuerURL)
        authOpenIDAuthorizationURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDAuthorizationURL)
        authOpenIDTokenURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDTokenURL)
        authOpenIDUserInfoURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDUserInfoURL)
        authOpenIDJwksURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDJwksURL)
        authOpenIDLogoutURL = try container.decodeIfPresent(String.self, forKey: .authOpenIDLogoutURL)
        authOpenIDTokenSigningAlgorithm = try container.decodeIfPresent(
            String.self,
            forKey: .authOpenIDTokenSigningAlgorithm
        )
        authOpenIDButtonText = try container.decodeIfPresent(String.self, forKey: .authOpenIDButtonText)
        authOpenIDAutoLaunch = try container.decodeIfPresent(Bool.self, forKey: .authOpenIDAutoLaunch)
        authOpenIDAutoRegister = try container.decodeIfPresent(Bool.self, forKey: .authOpenIDAutoRegister)
        authOpenIDMatchExistingBy = try container.decodeIfPresent(String.self, forKey: .authOpenIDMatchExistingBy)

        // backupSchedule can be either a String (cron expression) or Bool (false when disabled)
        if let schedule = try? container.decode(String.self, forKey: .backupSchedule) {
            backupSchedule = schedule
        } else {
            backupSchedule = nil
        }

        backupMaxKeepDays = try container.decodeIfPresent(Int.self, forKey: .backupMaxKeepDays)
        backupsToKeep = try container.decode(Int.self, forKey: .backupsToKeep)
        maxBackupSize = try container.decode(Double.self, forKey: .maxBackupSize)
        loggerDailyLogsToKeep = try container.decode(Int.self, forKey: .loggerDailyLogsToKeep)
        loggerScannerLogsToKeep = try container.decode(Int.self, forKey: .loggerScannerLogsToKeep)
        homeBookshelfView = try container.decode(Int.self, forKey: .homeBookshelfView)
        bookshelfView = try container.decode(Int.self, forKey: .bookshelfView)

        // podcastEpisodeSchedule can be either a String (cron expression) or Bool (false when disabled)
        if let schedule = try? container.decode(String.self, forKey: .podcastEpisodeSchedule) {
            podcastEpisodeSchedule = schedule
        } else {
            podcastEpisodeSchedule = nil
        }

        sortingIgnorePrefix = try container.decode(Bool.self, forKey: .sortingIgnorePrefix)
        sortingPrefixes = try container.decode([String].self, forKey: .sortingPrefixes)
        chromecastEnabled = try container.decode(Bool.self, forKey: .chromecastEnabled)
        dateFormat = try container.decode(String.self, forKey: .dateFormat)
        timeFormat = try container.decode(String.self, forKey: .timeFormat)
        language = try container.decode(String.self, forKey: .language)
        allowedOrigins = try container.decodeIfPresent([String].self, forKey: .allowedOrigins)
        logLevel = try container.decode(Int.self, forKey: .logLevel)
        version = try container.decode(String.self, forKey: .version)

        // buildNumber can be either a String or Int
        if let buildString = try? container.decode(String.self, forKey: .buildNumber) {
            buildNumber = buildString
        } else if let buildInt = try? container.decode(Int.self, forKey: .buildNumber) {
            buildNumber = String(buildInt)
        } else {
            buildNumber = nil
        }

        allowIframe = try container.decodeIfPresent(Bool.self, forKey: .allowIframe)
        authOpenIDSubfolderForRedirectURLs = try container.decodeIfPresent(
            String.self,
            forKey: .authOpenIDSubfolderForRedirectURLs
        )
        timeZone = try container.decodeIfPresent(String.self, forKey: .timeZone)
    }
}

extension ServerSettings: Sendable {}
