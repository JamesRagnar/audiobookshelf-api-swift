import Foundation
import RagnarNetworking

/// Checks server reachability and returns a JSON success flag.
public struct PingServer: Interface {
    // MARK: - Request

    /// Parameters for `GET /ping`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/ping"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to ping server.
        public init() {}
    }

    // MARK: - Response

    /// The server's reachability acknowledgement.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Will always be true.
        public let success: Bool
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
