import Foundation
import RagnarNetworking

/// This endpoint retrieves your user.
public struct GetYourUser: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/me"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve your user.
        public init() {}
    }

    // MARK: - Response

    /// The result returned by ``GetYourUser``.
    public typealias Response = User

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
