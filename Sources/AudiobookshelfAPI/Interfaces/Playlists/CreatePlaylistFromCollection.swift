import Foundation
import RagnarNetworking

/// This endpoint creates a playlist from a collection. The newly created playlist is returned.
public struct CreatePlaylistFromCollection: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/playlists/collection/{collectionID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to create playlist from collection.
        ///
        /// - Parameter collectionID: The ID of the collection.
        public init(collectionID: String) {
            self.path = "/api/playlists/collection/\(collectionID)"
        }
    }

    // MARK: - Response

    /// The result returned by ``CreatePlaylistFromCollection``.
    public typealias Response = Playlist

    // MARK: - Errors

    /// Endpoint failures reported by ``CreatePlaylistFromCollection``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The user cannot access any books contained in the collection (HTTP 400).
        case badRequest

        /// No collection with the given ID exists (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
