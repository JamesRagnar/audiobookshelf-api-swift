import Foundation
import RagnarNetworking

/// This endpoint removes a media progress entry from your user.
public struct RemoveMediaProgress: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/me/progress/{mediaProgressID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove media progress.
        ///
        /// - Parameter mediaProgressID: The ID of the media progress to remove.
        public init(
            mediaProgressID: String
        ) {
            self.path = "/api/me/progress/\(mediaProgressID)"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``RemoveMediaProgress``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
