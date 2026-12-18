import Foundation
import RagnarNetworking

/// Get episode download queue for a library.
public struct GetLibraryEpisodeDownloadQueue: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryId}/episode-downloads`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library episode download queue.
        ///
        /// - Parameter libraryId: The ID of the library.
        public init(libraryId: String) {
            self.path = "/api/libraries/\(libraryId)/episode-downloads"
        }
    }

    // MARK: - Response

    /// The active podcast download and queued downloads for a library.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The episode currently downloading. Omitted when nothing in this library is downloading.
        public let currentDownload: PodcastEpisodeDownload?

        /// The episodes queued behind the current download.
        public let queue: [PodcastEpisodeDownload]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryEpisodeDownloadQueue``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
