import Foundation
import RagnarNetworking

/// Fetch chapter data from Audnexus by ASIN.
/// HTTP 200 may contain a provider payload or an error object with `error` and `stringKey`.
public struct SearchChapters: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/search/chapters`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/search/chapters"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// - Parameters:
        ///   - asin: The Audible ASIN to look up.
        ///   - region: Audible region. The server defaults to `us` and lowercases this value.
        public init(asin: String, region: String? = nil) {
            var items = [URLQueryItem(name: "asin", value: asin)]
            items.appendIfPresent("region", region)
            self.queryItems = items
        }
    }

    // MARK: - Response

    /// The server forwards Audnexus JSON without imposing a chapter schema.
    public typealias Response = JSONValue

    // MARK: - Errors

    /// Endpoint failures reported by ``SearchChapters``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server could not complete the operation (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [.code(500, .error(AudiobookshelfError.internalServerError))]
    )
}
