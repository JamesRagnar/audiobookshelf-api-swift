import Foundation
import RagnarNetworking

/// Batch update library items.
public struct BatchUpdateLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/batch/update`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/items/batch/update"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = BatchBody

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/items/batch/update`.
        public init(updates: [Body.UpdateItem]) {
            self.body = BatchBody(updates: updates)
        }
    }

    // MARK: - Response

    /// The server's batch-update acknowledgement and update count.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the server reports success for the operation.
        public let success: Bool

        /// The number of updates reported by the server.
        public let updates: Int
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchUpdateLibraryItems``.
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

extension BatchUpdateLibraryItems.Request {
    /// The JSON body encoded by ``BatchUpdateLibraryItems/Request``.
    public struct BatchBody: RequestBody {
        private let updates: [UpdateItem]

        /// Creates a batch body retaining the supplied item-update order.
        public init(updates: [UpdateItem]) {
            self.updates = updates
        }

        public func encodeBody(using encoder: RequestEncoder) throws -> EncodedBody {
            let data = try encoder.encode(updates)
            return EncodedBody(data: data, contentType: "application/json")
        }

        /// A library-item identifier paired with its media update.
        public struct UpdateItem: Encodable, Sendable {
            /// The library-item identifier to update.
            public let id: String

            /// The media fields to update for this item.
            public let mediaPayload: UpdateLibraryItemMedia.Request.LibraryItemMediaPayload

            /// Pairs a library-item identifier with its media update.
            public init(id: String, mediaPayload: UpdateLibraryItemMedia.Request.LibraryItemMediaPayload) {
                self.id = id
                self.mediaPayload = mediaPayload
            }
        }
    }
}
