import Foundation
import RagnarNetworking

/// This endpoint retrieves all collections.
/// Aggregate permission filtering differs from single-collection and mutation responses.
/// At the inspected 2.38.0 implementation, an all-hidden collection is suppressed, but a
/// partially visible collection can still contain its original book list. This wrapper preserves
/// the returned wire representation; it does not apply consumer access policy.
public struct GetAllCollections: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/collections`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/collections"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve all collections.
        public init() {}
    }

    // MARK: - Response

    /// The collections visible to the authenticated user.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The collections visible in this response.
        public let collections: [Collection]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
