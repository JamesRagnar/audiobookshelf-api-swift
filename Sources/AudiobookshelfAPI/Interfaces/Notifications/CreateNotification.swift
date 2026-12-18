import Foundation
import RagnarNetworking

/// Create a new notification.
public struct CreateNotification: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/notifications`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/notifications"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/notifications`.
        public init(
            eventName: String,
            urls: [String],
            titleTemplate: String,
            bodyTemplate: String,
            libraryId: String? = nil,
            enabled: Bool = true,
            type: String? = nil
        ) {
            self.body = Payload(
                eventName: eventName,
                urls: urls,
                titleTemplate: titleTemplate,
                bodyTemplate: bodyTemplate,
                libraryId: libraryId,
                enabled: enabled,
                type: type
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``CreateNotification``.
    public typealias Response = NotificationSettings

    // MARK: - Errors

    /// Endpoint failures reported by ``CreateNotification``.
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

extension CreateNotification.Request {
    /// The JSON body encoded by ``CreateNotification/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let eventName: String

        let urls: [String]

        let titleTemplate: String

        let bodyTemplate: String

        let libraryId: String?

        let enabled: Bool

        let type: String?
    }
}
