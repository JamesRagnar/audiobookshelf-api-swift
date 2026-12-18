import Foundation
import RagnarNetworking

/// Get the cover image from a public share.
/// Requires the share_session_id cookie established by GetMediaShare.
public struct GetShareCover: Interface {
    // MARK: - Request

    /// Parameters for `GET /public/share/{slug}/cover`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to retrieve share cover.
        ///
        /// - Parameters:
        ///   - slug: The unique share identifier.
        public init(slug: String) {
            self.path = "/public/share/\(slug)/cover"
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``GetShareCover``.
    public enum AudiobookshelfError: Error, Sendable {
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
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}
