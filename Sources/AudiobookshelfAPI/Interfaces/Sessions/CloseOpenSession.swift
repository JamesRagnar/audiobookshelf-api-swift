import Foundation
import RagnarNetworking

/// This endpoint closes an open listening session. Optionally provide sync data to update the session before closing
/// it. Supply currentTime and timeListened together when syncing; the server does not validate partial sync data.
public struct CloseOpenSession: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/session/{sessionID}/close`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = CloseBody

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to close open session.
        ///
        /// - Parameters:
        ///   - sessionID: The ID of the listening session.
        ///   - currentTime: The current time (in seconds) of the playback position.
        ///   - timeListened: The amount of time (in seconds) the user has spent listening since the last session sync.
        ///   - duration: The total duration (in seconds) of the playing item.
        public init(
            sessionID: String,
            currentTime: Float? = nil,
            timeListened: Float? = nil,
            duration: Float? = nil
        ) {
            self.path = "/api/session/\(sessionID)/close"

            self.body = CloseBody(
                currentTime: currentTime,
                timeListened: timeListened,
                duration: duration
            )
        }
    }

    // MARK: - Response

    /// The raw UTF-8 response text returned by the server.
    public typealias Response = String

    // MARK: - Errors

    /// Endpoint failures reported by ``CloseOpenSession``.
    public enum AudiobookshelfError: Error, Sendable {
        /// User is not allowed to access another user's open session (HTTP 403).
        case forbidden

        /// No listening session with the provided ID is open, or the session belongs to another user (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension CloseOpenSession.Request {
    /// The JSON body encoded by ``CloseOpenSession/Request``.
    public struct CloseBody: RequestBody, Encodable, Sendable {
        /// The playback position, in fractional seconds.
        public let currentTime: Float?

        /// Listening time added by this synchronization, in fractional seconds.
        public let timeListened: Float?

        /// The media duration, in fractional seconds.
        public let duration: Float?
    }
}
