import Foundation
import RagnarNetworking

/// Match author metadata
public struct MatchAuthor: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/authors/{authorId}/match`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to match author.
        ///
        /// - Parameters:
        ///   - authorId: The ID of the author.
        ///   - query: Author name to search for (optional).
        ///   - asin: ASIN to look up (optional).
        ///   - region: Region code (optional, defaults to 'us').
        public init(
            authorId: String,
            query: String? = nil,
            asin: String? = nil,
            region: String? = nil
        ) {
            self.path = "/api/authors/\(authorId)/match"
            self.body = Payload(
                query: query,
                asin: asin,
                region: region
            )
        }
    }

    // MARK: - Response

    /// The matched author and whether its metadata changed.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports that data changed.
        public let updated: Bool

        /// The author returned by the operation.
        public let author: Author
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``MatchAuthor``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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

extension MatchAuthor.Request {
    /// The JSON body encoded by ``MatchAuthor/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let query: String?
        let asin: String?
        let region: String?

        private enum CodingKeys: String, CodingKey {
            case query = "q"
            case asin
            case region
        }
    }
}
