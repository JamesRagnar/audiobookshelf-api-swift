import Foundation
import RagnarNetworking

/// Update an API key's active state or owning user.
public struct UpdateAPIKey: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/api-keys/{keyId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update API key.
        ///
        /// Only `isActive` and `userId` can be changed. The key's name and expiry are baked into the
        /// JWT at creation and the server ignores any attempt to update them.
        ///
        /// - Parameters:
        ///   - keyId: The ID of the API key to update.
        ///   - isActive: Whether the key can be used to authenticate. Omit to leave unchanged.
        ///   - userId: The ID of the user the key acts as. Omit to leave unchanged.
        public init(
            keyId: String,
            isActive: Bool? = nil,
            userId: String? = nil
        ) {
            self.path = "/api/api-keys/\(keyId)"
            self.body = Payload(isActive: isActive, userId: userId)
        }
    }

    // MARK: - Response

    /// The API-key record returned after updating its settings.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The updated API key. The generated key itself is never returned again after creation.
        public let apiKey: APIKey
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateAPIKey``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension UpdateAPIKey.Request {
    /// The JSON body encoded by ``UpdateAPIKey/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let isActive: Bool?

        let userId: String?
    }
}
