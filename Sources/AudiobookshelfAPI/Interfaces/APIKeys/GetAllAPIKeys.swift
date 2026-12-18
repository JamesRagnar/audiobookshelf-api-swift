import Foundation
import RagnarNetworking

/// Get all API keys.
public struct GetAllAPIKeys: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/api-keys`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/api-keys"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `GET /api/api-keys`.
        public init() {}
    }

    // MARK: - Response

    /// The result returned by ``GetAllAPIKeys``.
    public typealias Response = APIKeys

    // MARK: - Errors

    /// Endpoint failures reported by ``GetAllAPIKeys``.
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

extension GetAllAPIKeys {
    /// The stored API-key records returned by the listing endpoint.
    public struct APIKeys: Decodable, Sendable, InterfaceResponse {
        /// The stored API-key records; generated secrets are not included.
        public let apiKeys: [APIKey]
    }
}
