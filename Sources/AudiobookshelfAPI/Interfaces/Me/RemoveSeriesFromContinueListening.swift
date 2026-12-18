import Foundation
import RagnarNetworking

/// Mutates the user's series-hide list rather than item progress.
/// This endpoint removes a series from the "Continue Listening" shelf.
public struct RemoveSeriesFromContinueListening: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/series/{seriesId}/remove-from-continue-listening`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove series from continue listening.
        ///
        /// - Parameter seriesId: The ID of the series to remove from continue listening.
        public init(seriesId: String) {
            self.path = "/api/me/series/\(seriesId)/remove-from-continue-listening"
        }
    }

    // MARK: - Response

    /// Full user on changed and already-satisfied operations (2.26.0+).
    public typealias Response = User

    /// Unknown series returns 404.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [.code(404, .error(AudiobookshelfError.notFound))]
    )
}
