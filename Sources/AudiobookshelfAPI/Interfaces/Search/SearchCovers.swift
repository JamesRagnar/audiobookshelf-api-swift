import Foundation
import RagnarNetworking

/// Search for cover images from metadata providers.
public struct SearchCovers: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/search/covers`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/search/covers"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// - Parameters:
        ///   - title: Required title or podcast search term.
        ///   - author: Optional book author.
        ///   - provider: Book metadata provider. The server defaults to `google`.
        ///   - podcast: Search podcast covers when true; provider and author do not affect that lookup.
        public init(
            title: String,
            author: String? = nil,
            provider: String? = nil,
            podcast: Bool = false
        ) {
            var items = [URLQueryItem(name: "title", value: title)]
            items.appendIfPresent("author", author)
            items.appendIfPresent("provider", provider)
            if podcast {
                items.append(URLQueryItem(name: "podcast", value: "1"))
            }
            self.queryItems = items
        }
    }

    // MARK: - Response

    /// Cover URL results returned by the metadata provider.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Cover URLs returned directly by the metadata providers.
        /// Null for an empty podcast title on server 2.31.0 and later.
        public let results: [String]?
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``SearchCovers``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The server could not complete the operation (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}
