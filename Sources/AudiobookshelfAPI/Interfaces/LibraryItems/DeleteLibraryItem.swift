import Foundation
import RagnarNetworking

/// Delete a library item.
/// `hardDelete` also removes its files; omission preserves files.
public struct DeleteLibraryItem: Interface {
    // MARK: - Request

    /// Parameters for `DELETE /api/items/{itemId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to delete library item.
        ///
        /// - Parameter itemId: The ID of the library item to delete.
        /// - Parameters:
        ///   - hardDelete: Whether to request hard deletion; nil leaves the query parameter unspecified.
        public init(itemId: String, hardDelete: Bool? = nil) {
            self.path = "/api/items/\(itemId)"
            self.queryItems = hardDelete.map { [URLQueryItem(name: "hard", value: $0 ? "1" : "0")] }
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``DeleteLibraryItem``.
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
