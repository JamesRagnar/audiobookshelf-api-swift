//
//  GetLibraryStats.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-22.
//

import Foundation
import RagnarNetworking

/// This endpoint returns a library's stats.
public struct GetLibraryStats: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Get Library Stats Request
        ///
        /// - Parameter libraryID: The ID of the library.
        public init(libraryID: String) {
            self.path = "/api/libraries/\(libraryID)/stats"
        }

    }

    // MARK: Response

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

    public enum AudiobookshelfError: Error, Sendable {

        /// The `limit` or `page` query parameter was not a non-negative integer.
        case badRequest

        /// You do not have access to this library.
        case forbidden

        case notFound

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// The user cannot access the library, or no library with the provided ID exists.
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}

public extension GetLibraryStats.Response {

    struct LibraryItemDurationStats: Decodable, Sendable {

        /// The ID of the library item.
        public let id: String

        /// The title of the library item.
        public let title: String?

        /// The duration (in seconds) of the library item.
        public let duration: Double?

    }

    struct LibraryItemSizeStats: Decodable, Sendable {

        /// The ID of the library item.
        public let id: String

        /// The title of the library item.
        public let title: String?

        /// The size (in bytes) of the library item.
        public let size: Int

    }

    struct AuthorStats: Decodable, Sendable {

        /// The ID of the author.
        public let id: String

        /// The author's name. Null when cleared through the author update endpoint.
        public let name: String?

        /// The number of books by the author in the library.
        public let count: Int

    }

    struct GenreStats: Decodable, Sendable {

        /// The name of the genre.
        public let genre: String

        /// The number of items in the library with the genre.
        public let count: Int

    }

}
