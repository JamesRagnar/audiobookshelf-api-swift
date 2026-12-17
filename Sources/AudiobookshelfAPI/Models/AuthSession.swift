//
//  AuthSession.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-07-27.
//

/// An active authentication session, representing one refresh token issued to one device.
///
/// This is unrelated to `PlaybackSession`, which tracks listening activity. An auth session is the
/// server-side record backing a refresh token, and deleting one logs that device out.
///
/// - Note: Requires server `>= 2.36.0`.
public struct AuthSession {

    /// The ID of the auth session.
    public let id: String

    /// The IP address recorded when the session was created, if available.
    public let ipAddress: String?

    /// The raw user agent recorded when the session was created, if available.
    public let userAgent: String?

    /// The `userAgent` parsed into display-friendly components.
    ///
    /// Null when there was no user agent, or when nothing could be parsed from it.
    public let deviceInfo: AuthSessionDeviceInfo?

    /// The time (in ms since POSIX epoch) when the session was created.
    public let createdAt: Int?

    /// The time (in ms since POSIX epoch) when the session was last refreshed.
    public let updatedAt: Int?

    /// Whether this session is the one the request was made with.
    ///
    /// The server compares the supplied refresh token with the stored current and previous tokens.
    /// This comparison does not check whether the previous token is still within its grace period.
    public let current: Bool

}

extension AuthSession: Decodable {}
extension AuthSession: Sendable {}
