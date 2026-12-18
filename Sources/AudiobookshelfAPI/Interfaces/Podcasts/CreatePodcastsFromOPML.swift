import Foundation
import RagnarNetworking

/// Bulk create podcasts from OPML RSS feed URLs.
public struct CreatePodcastsFromOPML: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/opml/create`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/opml/create"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to create podcasts from OPML.
        ///
        /// - Parameters:
        ///   - feeds: Array of RSS feed URLs.
        ///   - libraryId: The ID of the library to add podcasts to.
        ///   - folderId: The ID of the folder within the library.
        ///   - autoDownloadEpisodes: Whether to enable auto-download for episodes.
        public init(
            feeds: [String],
            libraryId: String,
            folderId: String,
            autoDownloadEpisodes: Bool = false
        ) {
            self.body = Payload(
                feeds: feeds,
                libraryId: libraryId,
                folderId: folderId,
                autoDownloadEpisodes: autoDownloadEpisodes
            )
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``CreatePodcastsFromOPML``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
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

extension CreatePodcastsFromOPML.Request {
    /// The JSON body encoded by ``CreatePodcastsFromOPML/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let feeds: [String]

        let libraryId: String

        let folderId: String

        let autoDownloadEpisodes: Bool
    }
}
