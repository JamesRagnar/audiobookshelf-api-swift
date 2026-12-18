import Foundation
import RagnarNetworking

/// Batch delete playback sessions.
public struct BatchDeleteSessions: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/sessions/batch/delete`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/sessions/batch/delete"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete a batch of sessions.
        ///
        /// - Parameters:
        ///   - sessionIds: Array of session IDs to delete.
        public init(sessionIds: [String]) {
            self.body = Payload(sessions: sessionIds)
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchDeleteSessions``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The server could not complete the operation (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension BatchDeleteSessions.Request {
    /// The JSON body encoded by ``BatchDeleteSessions/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let sessions: [String]
    }
}
