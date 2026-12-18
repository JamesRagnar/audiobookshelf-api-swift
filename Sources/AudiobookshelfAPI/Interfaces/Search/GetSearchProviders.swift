import Foundation
import RagnarNetworking

/// Get all available metadata search providers.
/// - Note: This endpoint was added in server `2.31.0`.
public struct GetSearchProviders: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/search/providers`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/search/providers"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/search/providers`.
        public init() {}
    }

    // MARK: - Response

    /// Available metadata providers grouped by search category.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The available providers grouped by search category.
        public let providers: Providers
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetSearchProviders``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Endpoint is unavailable on server versions before `2.31.0` (HTTP 404).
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

extension GetSearchProviders {
    /// Available metadata providers grouped by search category.
    public struct Providers: Decodable, Sendable {
        /// Providers that support book metadata searches.
        public let books: [Provider]

        /// Providers that support book-cover searches.
        public let booksCovers: [Provider]

        /// Providers that support podcast searches.
        public let podcasts: [Provider]
    }

    /// A provider identifier and its display label.
    public struct Provider: Decodable, Sendable {
        /// The provider identifier to send in search requests.
        public let value: String

        /// The provider display label.
        public let text: String
    }
}
