import Foundation
import RagnarNetworking

/// Batch get library items by their IDs.
public struct BatchGetLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/batch/get`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/items/batch/get"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to batch get library items.
        ///
        /// - Parameters:
        ///   - libraryItemIds: Array of library item IDs to retrieve.
        ///   - expanded: Legacy field transmitted but ignored; items are always expanded.
        public init(
            libraryItemIds: [String],
            expanded: Bool? = nil
        ) {
            self.body = Payload(
                libraryItemIds: libraryItemIds,
                expanded: expanded
            )
        }
    }

    // MARK: - Response

    /// The library items returned for the requested identifier list.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The requested library items, always expanded regardless of the `expanded` parameter.
        public let libraryItems: [LibraryItem]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchGetLibraryItems``.
    public enum AudiobookshelfError: Error, Sendable {
        /// You do not have access to one of the requested library items, or `libraryItemIDs` was empty. The server uses
        /// this code for both (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension BatchGetLibraryItems.Request {
    /// The JSON body encoded by ``BatchGetLibraryItems/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemIds: [String]

        let expanded: Bool?
    }
}
