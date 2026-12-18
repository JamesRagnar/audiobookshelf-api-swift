import Foundation
import RagnarNetworking

/// This endpoint returns a library's stats.
public struct GetLibraryStats: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries/{libraryID}/stats`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library stats.
        ///
        /// - Parameter libraryID: The ID of the library.
        public init(libraryID: String) {
            self.path = "/api/libraries/\(libraryID)/stats"
        }
    }

    // MARK: - Response

    /// Library totals and item, author and genre aggregates.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The total amount of library items in the library.
        public let totalItems: Int

        /// The total amount of authors. Omitted for podcast libraries.
        public let totalAuthors: Int?

        /// The total amount of genres in the library.
        public let totalGenres: Int

        /// The total duration (in seconds) of all items in the library.
        public let totalDuration: Double

        /// The items with the longest durations in the library.
        public let longestItems: [LibraryItemDurationStats]

        /// The total number of audio tracks in the library.
        public let numAudioTracks: Int

        /// The total size (in bytes) of all items in the library.
        public let totalSize: Int

        /// The items with the largest size in the library.
        public let largestItems: [LibraryItemSizeStats]

        /// The authors in the library. Omitted for podcast libraries.
        public let authorsWithCount: [AuthorStats]?

        /// The genres in the library.
        public let genresWithCount: [GenreStats]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryStats``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest

        /// You do not have access to this library (HTTP 403).
        case forbidden

        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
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

extension GetLibraryStats.Response {
    /// A library item paired with its duration statistic.
    public struct LibraryItemDurationStats: Decodable, Sendable {
        /// The ID of the library item.
        public let id: String

        /// The title of the library item.
        public let title: String?

        /// The duration (in seconds) of the library item.
        public let duration: Double?
    }

    /// A library item paired with its storage-size statistic.
    public struct LibraryItemSizeStats: Decodable, Sendable {
        /// The ID of the library item.
        public let id: String

        /// The title of the library item.
        public let title: String?

        /// The size (in bytes) of the library item.
        public let size: Int
    }

    /// An author and the number of associated books.
    public struct AuthorStats: Decodable, Sendable {
        /// The ID of the author.
        public let id: String

        /// The author's name. Null when cleared through the author update endpoint.
        public let name: String?

        /// The number of books by the author in the library.
        public let count: Int
    }

    /// A genre and the number of associated items.
    public struct GenreStats: Decodable, Sendable {
        /// The name of the genre.
        public let genre: String

        /// The number of items in the library with the genre.
        public let count: Int
    }
}
