import Foundation
import RagnarNetworking

/// Get all custom metadata providers.
public struct GetCustomMetadataProviders: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/custom-metadata-providers`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/custom-metadata-providers"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/custom-metadata-providers`.
        public init() {}
    }

    // MARK: - Response

    /// The server's stored custom metadata providers.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The configured custom metadata providers, as stored database rows.
        ///
        /// The server returns the records directly rather than the filtered client shape, so these
        /// carry `url` and `authHeaderValue` and have no `slug`.
        public let providers: [StoredCustomMetadataProvider]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetCustomMetadataProviders``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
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
