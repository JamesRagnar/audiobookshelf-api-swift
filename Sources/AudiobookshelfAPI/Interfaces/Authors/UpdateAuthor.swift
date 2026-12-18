import Foundation
import RagnarNetworking

/// Update author metadata.
public struct UpdateAuthor: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/authors/{authorId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update author.
        ///
        /// - Parameters:
        ///   - authorId: The ID of the author to update.
        ///   - name: The new name of the author.
        ///   - description: The new description of the author.
        ///   - imagePath: Legacy field ignored by the server. Use `UploadAuthorImage` or `DeleteAuthorImage` instead.
        ///   - asin: The new ASIN of the author.
        public init(
            authorId: String,
            name: String? = nil,
            description: String? = nil,
            imagePath: String? = nil,
            asin: String? = nil
        ) {
            self.path = "/api/authors/\(authorId)"
            self.body = Payload(
                name: name.map { .value($0) },
                description: description.map { .value($0) },
                imagePath: imagePath,
                asin: asin.map { .value($0) }
            )
        }

        /// Applies a partial update. Use `.null` to explicitly clear a nullable field.
        public init(authorId: String, update: Payload) {
            self.path = "/api/authors/\(authorId)"
            self.body = update
        }
    }

    // MARK: - Response

    /// The updated author and the server's merge/change indicators.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The updated author. When `merged` is true this is the author that was merged into.
        public let author: Author

        /// Whether renaming the author caused it to be merged into an existing author of that name.
        public let merged: Bool?

        /// Whether any field actually changed. Absent when the author was merged.
        public let updated: Bool?
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateAuthor``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The request body contained no updatable keys (HTTP 400).
        case badRequest

        /// You do not have the update permission (HTTP 403).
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

extension UpdateAuthor.Request {
    /// The JSON body encoded by ``UpdateAuthor/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let name: NullableUpdate<String>?

        let description: NullableUpdate<String>?

        let imagePath: String?

        let asin: NullableUpdate<String>?

        /// Omits unchanged fields; explicit null is distinct from an omitted key.
        public init(
            name: NullableUpdate<String>? = nil,
            description: NullableUpdate<String>? = nil,
            imagePath: String? = nil,
            asin: NullableUpdate<String>? = nil
        ) {
            self.name = name
            self.description = description
            self.imagePath = imagePath
            self.asin = asin
        }
    }
}
