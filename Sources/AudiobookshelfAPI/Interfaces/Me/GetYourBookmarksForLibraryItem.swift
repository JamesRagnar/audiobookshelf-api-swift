import Foundation
import RagnarNetworking

/// This endpoint retrieves your bookmarks for a single library item.
///
/// - Note: Requires server `>= 2.36.0`.
public struct GetYourBookmarksForLibraryItem: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/me/bookmarks/{libraryItemID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve your bookmarks for library item.
        ///
        /// - Parameter libraryItemID: The ID of the library item to retrieve bookmarks for.
        public init(
            libraryItemID: String
        ) {
            self.path = "/api/me/bookmarks/\(libraryItemID)"
        }
    }

    // MARK: - Response

    /// The authenticated user's bookmarks for the requested item.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Your bookmarks for the requested library item. Empty if there are none.
        public let bookmarks: [AudioBookmark]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``GetYourBookmarksForLibraryItem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// You do not have access to the requested library item (HTTP 403).
        case forbidden

        /// No library item was found with the given ID (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
