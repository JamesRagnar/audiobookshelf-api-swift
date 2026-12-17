//
//  ReorderLibraries.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Reorder libraries by setting display order.
public struct ReorderLibraries: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String = "/api/libraries/order"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        public init(libraries: [LibraryOrder]) {
            self.body = Payload(libraries: libraries)
        }

    }

    // MARK: Response

    public struct Response: Decodable, Sendable, InterfaceResponse {

        /// All libraries in their new display order.
        public let libraries: [Library]

    }

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        case forbidden

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )

}

public extension ReorderLibraries {

    struct LibraryOrder: Encodable, Sendable {

        public let id: String

        public let displayOrder: Int

        private enum CodingKeys: String, CodingKey {
            case id
            case displayOrder = "newOrder"
        }

        public init(id: String, displayOrder: Int) {
            self.id = id
            self.displayOrder = displayOrder
        }

    }

}

public extension ReorderLibraries.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let libraries: [ReorderLibraries.LibraryOrder]

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(libraries)
        }

    }

}
