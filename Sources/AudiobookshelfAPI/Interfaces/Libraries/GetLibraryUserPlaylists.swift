import Foundation
import RagnarNetworking

/// This endpoint returns a library's playlists for the authenticated user.
public struct GetLibraryUserPlaylists: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/playlists`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library user playlists.
        ///
        /// - Parameters:
        ///   - libraryID: The ID of the library.
        ///   - limit: Limit the number of returned results per page. If 0 or omitted, no limit will be applied.
        ///   - page: The page number (0 indexed) to request. If there is no limit applied, then page has no effect.
        public init(
            libraryID: String,
            limit: Int? = nil,
            page: Int? = nil
        ) {
            self.path = "/api/libraries/\(libraryID)/playlists"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("limit", limit?.description)
            queryItems.appendIfPresent("page", page?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// A page of playlists for the requested library and user.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The requested playlists.
        public let results: [Playlist]

        /// The total number of results.
        public let total: Int

        /// The limit set in the request.
        public let limit: Int

        /// The page set in request.
        public let page: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryUserPlaylists``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
        case notFound

        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden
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
