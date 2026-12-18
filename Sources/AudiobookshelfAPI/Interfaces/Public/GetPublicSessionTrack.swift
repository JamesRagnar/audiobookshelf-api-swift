import Foundation
import RagnarNetworking

/// Get audio track from a public playback session.
public struct GetPublicSessionTrack: Interface {
    // MARK: - Request

    /// Parameters for `GET /public/session/{sessionId}/track/{trackIndex}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to retrieve public session track.
        ///
        /// - Parameters:
        ///   - sessionId: The playback session ID (UUID).
        ///   - trackIndex: The audio track index.
        public init(sessionId: String, trackIndex: Int) {
            self.path = "/public/session/\(sessionId)/track/\(trackIndex)"
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``GetPublicSessionTrack``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server could not complete the operation (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        additionalSuccesses: [.exact(204)],
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}
