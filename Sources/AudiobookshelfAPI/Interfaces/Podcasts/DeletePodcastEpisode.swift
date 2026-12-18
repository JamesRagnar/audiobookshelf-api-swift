import Foundation
import RagnarNetworking

/// Delete a podcast episode.
public struct DeletePodcastEpisode: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/podcasts/{podcastId}/episode/{episodeId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete podcast episode.
        ///
        /// - Parameters:
        ///   - podcastId: The ID of the podcast library item.
        ///   - episodeId: The ID of the episode to delete.
        ///   - hardDelete: If true, deletes the audio file from filesystem (optional).
        public init(
            podcastId: String,
            episodeId: String,
            hardDelete: Bool? = nil
        ) {
            self.path = "/api/podcasts/\(podcastId)/episode/\(episodeId)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("hard", hardDelete.map { $0 ? "1" : "0" })
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``DeletePodcastEpisode``.
    public typealias Response = LibraryItem

    // MARK: - Errors

    /// Endpoint failures reported by ``DeletePodcastEpisode``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The library item exists but is not a podcast (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}
