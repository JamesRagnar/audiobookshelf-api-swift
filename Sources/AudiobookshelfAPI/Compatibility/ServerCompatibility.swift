//
//  ServerCompatibility.swift
//  AudiobookshelfAPI
//

/// The result of evaluating a server version string against the package's known-compatible range.
public enum CompatibilityResult: Sendable, Equatable {

    /// The server version is in the stable range or is an explicitly audited prerelease.
    case supported

    /// The server version is below the minimum supported version.
    case belowMinimum

    /// The server version is above the highest tested minor version line.
    case aboveTestedRange

    /// The version string is neither a recognized stable release nor an audited prerelease.
    case unknownVersionFormat

}

/// Evaluates audiobookshelf server version strings against the package's known-compatible range.
///
/// The overall range is supported, but individual operations may differ between patch releases.
///
/// - Minimum supported minor: **2.26**
/// - Maximum supported stable minor: **2.38**
/// - Audited prerelease: **3.0.0-beta**; see compatibility documentation for the source pin.
public enum ServerCompatibility: Sendable {

    private static let auditedPrereleases: Set<String> = ["3.0.0-beta"]

    private static let minimumVersion = Version(major: 2, minor: 26, patch: 0)
    private static let maximumTestedVersion = Version(major: 2, minor: 38, patch: .max)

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
        if version > maximumTestedVersion {
            return .aboveTestedRange
        }
        return .supported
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
