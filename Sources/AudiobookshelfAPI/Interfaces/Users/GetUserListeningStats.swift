import Foundation
import RagnarNetworking

/// Get a user's listening statistics.
public struct GetUserListeningStats: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/users/{userId}/listening-stats`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/users/{userId}/listening-stats`.
        public init(userId: String) {
            self.path = "/api/users/\(userId)/listening-stats"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetUserListeningStats``.
    public typealias Response = UserListeningStats

    // MARK: - Errors

    /// Endpoint failures reported by ``GetUserListeningStats``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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

extension GetUserListeningStats {
    /// Listening totals and recent sessions for the requested user.
    public struct UserListeningStats: Decodable, Sendable, InterfaceResponse {
        /// Total listening time, in seconds.
        public let totalTime: Double

        /// Item aggregates use the same producer as the current-user statistics endpoint.
        public let items: [String: GetYourListeningStats.Response.ListenedItem]

        /// Listening time in seconds, keyed by date.
        public let days: [String: Double]

        /// Listening time in seconds, keyed by day of the week.
        public let dayOfWeek: [String: Double]

        /// Listening time today, in seconds.
        public let today: Double

        /// The most recent listening sessions included in the statistics.
        public let recentSessions: [PlaybackSession]
    }
}
