import Foundation
import RagnarNetworking

/// Remove all metadata files from a library.
public struct RemoveLibraryMetadataFiles: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/libraries/{libraryId}/remove-metadata`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// - Parameter fileExtension: `abs` selects metadata.abs; omission selects metadata.json.
        /// - Parameters:
        ///   - libraryId: The library whose metadata files should be removed.
        public init(libraryId: String, fileExtension: String? = nil) {
            self.path = "/api/libraries/\(libraryId)/remove-metadata"
            self.queryItems = fileExtension.map { [URLQueryItem(name: "ext", value: $0)] }
        }
    }

    // MARK: - Response

    /// The result returned by ``RemoveLibraryMetadataFiles``.
    public typealias Response = RemoveMetadataFilesResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``RemoveLibraryMetadataFiles``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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

extension RemoveLibraryMetadataFiles {
    /// The counts of metadata files found and removed.
    public struct RemoveMetadataFilesResponse: Decodable, Sendable, InterfaceResponse {
        /// The number of metadata files found by the operation.
        public let found: Int

        /// Omitted when no matching metadata files were found.
        public let removed: Int?
    }
}
