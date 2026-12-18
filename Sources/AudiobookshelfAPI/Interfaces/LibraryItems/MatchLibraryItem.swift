import Foundation
import RagnarNetworking

/// Match a library item with external metadata provider.
public struct MatchLibraryItem: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/{itemId}/match`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/items/{itemId}/match`.
        public init(
            itemId: String,
            provider: String,
            title: String? = nil,
            author: String? = nil,
            isbn: String? = nil,
            asin: String? = nil,
            overrideCover: Bool? = nil,
            overrideDetails: Bool? = nil
        ) {
            self.path = "/api/items/\(itemId)/match"
            self.body = Payload(
                provider: provider,
                title: title,
                author: author,
                isbn: isbn,
                asin: asin,
                overrideCover: overrideCover,
                overrideDetails: overrideDetails
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``MatchLibraryItem``.
    public typealias Response = MatchResult

    // MARK: - Errors

    /// Endpoint failures reported by ``MatchLibraryItem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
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

extension MatchLibraryItem {
    /// The match outcome, optional updated item and provider warning.
    public struct MatchResult: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports that matching changed the item, when supplied.
        public let updated: Bool?

        /// The library item returned by the operation.
        public let libraryItem: LibraryItem?

        /// A provider warning returned with the match result.
        public let warning: String?
    }
}

extension MatchLibraryItem.Request {
    /// The JSON body encoded by ``MatchLibraryItem/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let provider: String

        let title: String?

        let author: String?

        let isbn: String?

        let asin: String?

        let overrideCover: Bool?

        let overrideDetails: Bool?
    }
}
