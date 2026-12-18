import Foundation
import RagnarNetworking

/// This endpoint removes a library item, that has media progress associated with your user, from your "Continue
/// Listening" shelf. Your user is returned.
public struct RemoveContinueListeningItem: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/progress/{mediaProgressID}/remove-from-continue-listening`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Remove Continue Listening Item
        ///
        /// - Parameter mediaProgressID: The ID of the media progress that refers to the library item to remove.
        public init(mediaProgressID: String) {
            self.path = "/api/me/progress/\(mediaProgressID)/remove-from-continue-listening"
        }
    }

    // MARK: - Response

    /// The result returned by ``RemoveContinueListeningItem``.
    public typealias Response = User

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
