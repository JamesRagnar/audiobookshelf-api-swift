import Foundation
import RagnarNetworking

/// This endpoint retrieves library items that are in progress (started, not finished).
public struct GetLibraryItemsInProgress: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/items-in-progress`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/me/items-in-progress"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library items in progress.
        ///
        /// - Parameter limit: A limit for how many library items to return.
        public init(
            limit: Int? = nil
        ) {
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("limit", limit?.description)
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// The library items in the authenticated user's Continue Listening state.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The in progress library items.
        public let libraryItems: [LibraryItem]
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}
