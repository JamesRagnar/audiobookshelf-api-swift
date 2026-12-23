/// The result of evaluating a server version string against the package's known-compatible range.
public enum CompatibilityResult: Sendable, Equatable {
    /// The server version is in the stable range or is an explicitly audited prerelease.
    case supported

    /// The server version is below the minimum supported version.
    case belowMinimum

    /// The stable server version is above the minimum and outside the supported releases.
    case aboveTestedRange

    /// The version string is neither a recognized stable release nor an audited prerelease.
    case unknownVersionFormat
}

/// Evaluates Audiobookshelf server version strings against the package's known-compatible releases.
///
/// The overall range is supported, but individual operations may differ between patch releases.
///
/// - Minimum supported minor: **2.26**
/// - Supported 2.x releases: **2.26.0 through 2.39.x**
/// - Supported 3.x releases: **3.0.0 and 3.0.1**
/// - Audited prerelease: **3.0.0-beta**; see compatibility documentation for the source pin.
public enum ServerCompatibility: Sendable {
    private static let auditedPrereleases: Set<String> = ["3.0.0-beta"]

    private static let minimumVersion = Version(major: 2, minor: 26, patch: 0)
    private static let maximumTested2Version = Version(major: 2, minor: 39, patch: .max)
    private static let supported3Versions =
        Version(major: 3, minor: 0, patch: 0)...Version(major: 3, minor: 0, patch: 1)

    /// Evaluates a stable `MAJOR.MINOR.PATCH` release against the supported range.
    /// Explicitly audited prereleases are supported. Other suffixes remain unrecognized.
    /// Prerelease labels may be reused; the documented source revision bounds the audit evidence.
    public static func evaluate(serverVersion: String) -> CompatibilityResult {
        if auditedPrereleases.contains(serverVersion) { return .supported }
        guard let version = Version(parsing: serverVersion) else {
            return .unknownVersionFormat
        }
        if version < minimumVersion {
            return .belowMinimum
        }
        if version <= maximumTested2Version || supported3Versions.contains(version) {
            return .supported
        }
        return .aboveTestedRange
    }

    /// Returns `true` only when `evaluate` returns `.supported`.
    public static func isSupported(serverVersion: String) -> Bool {
        evaluate(serverVersion: serverVersion) == .supported
    }
}

// MARK: - Version

private struct Version: Comparable {
    let major: Int
    let minor: Int
    let patch: Int

    init(major: Int, minor: Int, patch: Int) {
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    /// Parses a version string of the form `MAJOR.MINOR.PATCH`.
    init?(parsing raw: String) {
        let parts = raw.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3,
              let major = Self.component(parts[0]),
              let minor = Self.component(parts[1]),
              let patch = Self.component(parts[2]) else {
            return nil
        }
        self.major = major
        self.minor = minor
        self.patch = patch
    }

    private static func component(_ raw: Substring) -> Int? {
        guard !raw.isEmpty,
              raw.count == 1 || raw.first != "0",
              raw.utf8.allSatisfy({ (48...57).contains($0) }) else {
            return nil
        }
        return Int(raw)
    }

    static func < (lhs: Version, rhs: Version) -> Bool {
        if lhs.major != rhs.major { return lhs.major < rhs.major }
        if lhs.minor != rhs.minor { return lhs.minor < rhs.minor }
        return lhs.patch < rhs.patch
    }
}
