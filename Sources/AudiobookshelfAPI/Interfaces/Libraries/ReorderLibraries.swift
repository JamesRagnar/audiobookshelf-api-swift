import Foundation
import RagnarNetworking

/// Reorder libraries by setting display order.
public struct ReorderLibraries: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/libraries/order`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/libraries/order"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/libraries/order`.
        public init(libraries: [LibraryOrder]) {
            self.body = Payload(libraries: libraries)
        }
    }

    // MARK: - Response

    /// The libraries returned after applying their display order.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// All libraries in their new display order.
        public let libraries: [Library]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``ReorderLibraries``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )
}

extension ReorderLibraries {
    /// A library identifier paired with its replacement display order.
    public struct LibraryOrder: Encodable, Sendable {
        /// The library identifier whose order is being changed.
        public let id: String

        /// The replacement library order, encoded as `newOrder`.
        public let displayOrder: Int

        private enum CodingKeys: String, CodingKey {
            case id
            case displayOrder = "newOrder"
        }

        /// Associates a library identifier with its replacement display order.
        public init(id: String, displayOrder: Int) {
            self.id = id
            self.displayOrder = displayOrder
        }
    }
}

extension ReorderLibraries.Request {
    /// The JSON body encoded by ``ReorderLibraries/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraries: [ReorderLibraries.LibraryOrder]

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(libraries)
        }
    }
}
