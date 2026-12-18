import Foundation
import RagnarNetworking

/// This endpoint retrieves all libraries accessible to the user.
public struct GetAllLibraries: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/libraries`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/libraries"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve all libraries.
        public init() {}
    }

    // MARK: - Response

    /// The libraries accessible to the authenticated user.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The libraries visible to the authenticated user.
        public let libraries: [Library]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
