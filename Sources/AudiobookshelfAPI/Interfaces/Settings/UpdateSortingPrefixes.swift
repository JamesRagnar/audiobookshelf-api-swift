import Foundation
import RagnarNetworking

/// Update sorting prefixes for titles.
public struct UpdateSortingPrefixes: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/sorting-prefixes`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String = "/api/sorting-prefixes"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update sorting prefixes.
        ///
        /// - Parameters:
        ///   - prefixes: Array of sorting prefixes (e.g., ["the", "a", "an"]).
        public init(prefixes: [String]) {
            self.body = Payload(sortingPrefixes: prefixes)
        }
    }

    // MARK: - Response

    /// The affected row count and server settings after changing sort prefixes.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The number of rows changed while applying sorting prefixes.
        public let rowsUpdated: Int

        /// The server settings returned by the operation.
        public let serverSettings: ServerSettings
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateSortingPrefixes``.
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

extension UpdateSortingPrefixes.Request {
    /// The JSON body encoded by ``UpdateSortingPrefixes/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let sortingPrefixes: [String]
    }
}
