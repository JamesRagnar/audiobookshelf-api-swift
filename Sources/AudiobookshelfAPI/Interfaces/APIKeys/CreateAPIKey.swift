import Foundation
import RagnarNetworking

/// Creates an API key for the specified user. Requires an administrator.
public struct CreateAPIKey: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/api-keys`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/api-keys"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a key on 2.26.0+; name, userId and isActive are always transmitted.
        /// - Parameters:
        ///   - name: Required display name (wire key name).
        ///   - userId: Required owning user ID (wire key userId).
        ///   - isActive: Authentication-enabled flag. The true default is explicitly sent.
        ///     Omission by other clients means false.
        ///   - expiresIn: Lifetime in seconds from creation. Nil or zero creates a non-expiring key.
        public init(name: String, userId: String, isActive: Bool = true, expiresIn: Int? = nil) {
            self.body = Payload(name: name, userId: userId, isActive: isActive, expiresIn: expiresIn)
        }
    }

    // MARK: - Response

    /// The newly generated API-key secret and its stored record.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The newly created API key.
        public let apiKey: CreatedAPIKey
    }

    /// A newly created API key, carrying the generated secret alongside the stored record.
    ///
    /// The server spreads the stored record into the same object as the secret, so both are decoded
    /// from one container.
    public struct CreatedAPIKey: Decodable, Sendable {
        /// The generated key itself.
        ///
        /// This is the only response that ever contains it; the server does not return it again.
        public let apiKey: String

        /// The stored API key record.
        public let details: APIKey

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            apiKey = try container.decode(String.self, forKey: .apiKey)
            details = try APIKey(from: decoder)
        }

        private enum CodingKeys: String, CodingKey {
            case apiKey
        }
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``CreateAPIKey``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The API key could not be created (HTTP 500).
        case internalServerError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(500, .error(AudiobookshelfError.internalServerError))
        ]
    )
}

extension CreateAPIKey.Request {
    /// The JSON body encoded by ``CreateAPIKey/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let name: String
        let userId: String
        let isActive: Bool
        let expiresIn: Int?
    }
}
