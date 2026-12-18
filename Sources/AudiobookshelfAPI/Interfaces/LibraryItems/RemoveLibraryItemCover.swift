import Foundation
import RagnarNetworking

/// Remove cover image from a library item.
public struct RemoveLibraryItemCover: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/items/{itemId}/cover`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to remove library item cover.
        ///
        /// - Parameter itemId: The ID of the library item.
        public init(itemId: String) {
            self.path = "/api/items/\(itemId)/cover"
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``RemoveLibraryItemCover``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// You do not have access to this library item, or you lack the required permission (HTTP 403).
        case forbidden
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
