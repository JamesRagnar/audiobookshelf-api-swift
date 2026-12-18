import Foundation
import RagnarNetworking

/// Validate a cron expression for scheduled tasks.
public struct ValidateCronExpression: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/validate-cron`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/validate-cron"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to validate cron expression.
        ///
        /// - Parameters:
        ///   - expression: The cron expression to validate.
        public init(expression: String) {
            self.body = Payload(expression: expression)
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``ValidateCronExpression``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest))
        ]
    )
}

extension ValidateCronExpression.Request {
    /// The JSON body encoded by ``ValidateCronExpression/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let expression: String
    }
}
