import Foundation
import RagnarNetworking

/// Fire a global test notification event.
public struct FireTestEvent: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/notifications/test`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/notifications/test"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to fire test event.
        ///
        /// - Parameters:
        ///   - fail: Set to true to intentionally fail the test notification.
        public init(fail: Bool = false) {
            var queryItems: [URLQueryItem] = []
            if fail {
                queryItems.append(URLQueryItem(name: "fail", value: "1"))
            }
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``FireTestEvent``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Only admins may manage notifications (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}
