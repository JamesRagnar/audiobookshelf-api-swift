import Foundation
import RagnarNetworking

/// Get server statistics.
public struct GetServerStats: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/stats/server`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/stats/server"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/stats/server`.
        public init() {}
    }

    // MARK: - Response

    /// Storage and file-count aggregates for books, podcasts and all media.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Storage and file counts for book libraries.
        public let books: MediaStats

        /// Storage and file counts for podcast libraries.
        public let podcasts: MediaStats

        /// Combined storage and file counts across media categories.
        public let total: MediaStats
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetServerStats``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Only admins may read server statistics (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension GetServerStats {
    /// Storage and file counts for a media category.
    public struct MediaStats: Decodable, Sendable {
        /// The total media size, in bytes.
        public let totalSize: Int

        /// The number of library items.
        public let numItems: Int

        /// The number of audio files.
        public let numAudioFiles: Int
    }
}
