import Foundation
import RagnarNetworking

/// Update playback progress for a public share.
/// Requires the share_session_id cookie established by GetMediaShare.
public struct UpdateShareProgress: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /public/share/{slug}/progress`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to update share progress.
        ///
        /// - Parameters:
        ///   - slug: The unique share identifier.
        ///   - currentTime: Current playback position in seconds.
        public init(
            slug: String,
            currentTime: Double
        ) {
            self.path = "/public/share/\(slug)/progress"
            self.body = Payload(currentTime: currentTime)
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateShareProgress``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(204),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension UpdateShareProgress.Request {
    /// The JSON body encoded by ``UpdateShareProgress/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let currentTime: Double
    }
}
