import Foundation
import RagnarNetworking

/// This endpoint is a simple check to see if the server is operating and can respond.
public struct Healthcheck: Interface {
    // MARK: - Request

    /// Parameters for `GET /healthcheck`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/healthcheck"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to check server health.
        public init() {}
    }

    // MARK: - Response

    /// The raw UTF-8 response text returned by the server.
    public typealias Response = String

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
