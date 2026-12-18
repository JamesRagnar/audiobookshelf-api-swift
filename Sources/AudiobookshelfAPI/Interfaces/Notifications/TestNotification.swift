import Foundation
import RagnarNetworking

/// Test a specific notification by sending a test message.
public struct TestNotification: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/notifications/{notificationId}/test`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to test notification.
        ///
        /// - Parameters:
        ///   - notificationId: The ID of the notification to test.
        public init(notificationId: String) {
            self.path = "/api/notifications/\(notificationId)/test"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``TestNotification``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The server could not complete the operation (HTTP 500).
        case internalError

        /// Only admins may manage notifications (HTTP 403).
        case forbidden

        /// No notification exists with the given ID (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}
