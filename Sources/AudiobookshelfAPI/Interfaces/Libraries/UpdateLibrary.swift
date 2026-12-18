import Foundation
import RagnarNetworking

/// Update library configuration.
public struct UpdateLibrary: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/libraries/{libraryId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update library.
        ///
        /// - Parameters:
        ///   - libraryId: The ID of the library to update.
        ///   - name: The new name of the library.
        ///   - folders: Complete replacement wire folders list (2.26.0+). Nil preserves all;
        ///     [] removes all folders and associated library items. Retain existing folders by ID.
        ///   - icon: The icon for the library.
        ///   - provider: The metadata provider for the library.
        ///   - mediaType: Optional wire mediaType, book or podcast; nil omits.
        ///   - displayOrder: Optional wire displayOrder integer; nil preserves.
        ///   - settings: Optional partial wire settings; nil preserves (2.26.0+).
        public init(
            libraryId: String,
            name: String? = nil,
            folders: [LibraryFolderUpdate]? = nil,
            icon: String? = nil,
            provider: String? = nil,
            mediaType: String? = nil,
            displayOrder: Int? = nil,
            settings: LibrarySettingsUpdate? = nil
        ) {
            self.path = "/api/libraries/\(libraryId)"
            self.body = Payload(
                name: name,
                folders: folders,
                icon: icon,
                provider: provider,
                mediaType: mediaType,
                displayOrder: displayOrder,
                settings: settings
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``UpdateLibrary``.
    public typealias Response = Library

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateLibrary``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// Invalid library configuration payload (HTTP 400).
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

extension UpdateLibrary.Request {
    /// The JSON body encoded by ``UpdateLibrary/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let name: String?

        let folders: [LibraryFolderUpdate]?

        let icon: String?

        let provider: String?
        let mediaType: String?
        let displayOrder: Int?
        let settings: LibrarySettingsUpdate?
    }
}
