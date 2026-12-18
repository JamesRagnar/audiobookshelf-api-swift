import Foundation
import RagnarNetworking

/// Get yearly listening statistics for the authenticated user.
public struct GetYearStats: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/stats/year/{year}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve year stats.
        ///
        /// - Parameter year: Required year in 2000...9999 (2.26.0+).
        public init(year: Int) {
            self.path = "/api/me/stats/year/\(year)"
        }
    }

    // MARK: - Response

    /// The result returned by ``GetYearStats``.
    public typealias Response = YearStats

    // MARK: - Errors

    /// Endpoint failures reported by ``GetYearStats``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Year must be an integer in 2000...9999 (HTTP 400).
        case badRequest
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [.code(400, .error(AudiobookshelfError.badRequest))]
    )
}
