import Foundation
import RagnarNetworking

/// This endpoint retrieves every media progress entry on your user.
///
/// The same entries are included on the `GetYourUser` response. This endpoint exists to fetch them
/// without the rest of the user payload.
///
/// - Note: Requires server `>= 2.36.0`.
public struct GetAllMediaProgress: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/progress`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/me/progress"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve all media progress.
        public init() {}
    }

    // MARK: - Response

    /// The authenticated user's media-progress records.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Every media progress entry on your user. Empty if there are none.
        public let mediaProgress: [MediaProgress]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
