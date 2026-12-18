import Foundation
import RagnarNetworking

/// This endpoint starts a scan of a library's folders for new library items and changes to existing library items.
public struct ScanLibraryFolders: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/libraries/{libraryID}/scan`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to scan library folders.
        ///
        /// - Parameters:
        ///   - libraryID: The ID of the library.
        ///   - force: Whether to force a rescan for all of a library's items. 0 for false, 1 for true.
        public init(
            libraryID: String,
            force: Bool? = nil
        ) {
            self.path = "/api/libraries/\(libraryID)/scan"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("force", force?.binaryString)
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``ScanLibraryFolders``.
    public enum AudiobookshelfError: Error, Sendable {
        /// An admin user is required to start a scan (HTTP 403).
        case forbidden

        /// The user cannot access the library, or no library with the provided ID exists (HTTP 404).
        case notFound

        /// The `limit` or `page` query parameter was not a non-negative integer (HTTP 400).
        case badRequest
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
