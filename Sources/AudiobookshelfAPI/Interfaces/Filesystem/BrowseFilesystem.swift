import Foundation
import RagnarNetworking

/// Browse the server filesystem.
public struct BrowseFilesystem: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/filesystem`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/filesystem"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/filesystem`.
        public init(path: String? = nil) {
            self.init(path: path, level: nil)
        }

        /// The server echoes level onto directories; it does not select recursion depth.
        public init(path: String? = nil, level: Int?) {
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("path", path)
            queryItems.appendIfPresent("level", level?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``BrowseFilesystem``.
    public typealias Response = BrowseFilesystemResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``BrowseFilesystem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension BrowseFilesystem {
    /// Filesystem conventions and directory entries returned by the browser.
    public struct BrowseFilesystemResponse: Decodable, Sendable, InterfaceResponse {
        /// Whether the server uses POSIX filesystem paths.
        public let posix: Bool

        /// The directory entries returned for the requested path.
        public let directories: [Directory]
    }

    /// A directory entry returned by the server filesystem browser.
    public struct Directory: Decodable, Sendable {
        public let path: String

        /// The directory name returned by the browser.
        public let dirname: String

        /// The directory level reported by the server.
        public let level: Int
    }
}
