import Foundation
import RagnarNetworking

/// This endpoint retrieves your media progress that is associated with the given library item ID or podcast episode ID.
public struct GetMediaProgress: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/progress/{libraryItemID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve media progress.
        ///
        /// - Parameters:
        ///   - libraryItemID: The ID of the library item to retrieve the media progress for.
        ///   - episodeID: The ID of the podcast episode to retrieve the media progress for.
        public init(
            libraryItemID: String,
            episodeID: String?
        ) {
            var path = "/api/me/progress/\(libraryItemID)"
            if let episodeID = episodeID {
                path += "/\(episodeID)"
            }

            self.path = path
        }
    }

    // MARK: - Response

    /// The result returned by ``GetMediaProgress``.
    public typealias Response = MediaProgress

    // MARK: - Errors

    /// Endpoint failures reported by ``GetMediaProgress``.
    public enum AudiobookshelfError: Error, Sendable {
        /// No media progress was found that matches the given IDs (HTTP 404).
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
