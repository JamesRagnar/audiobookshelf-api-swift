//
//  DeleteLibraryItem.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Delete a library item.
/// `hardDelete` also removes its files; omission preserves files.
public struct DeleteLibraryItem: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .delete

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Delete Library Item Request
        ///
        /// - Parameter itemId: The ID of the library item to delete.
        public init(itemId: String, hardDelete: Bool? = nil) {
            self.path = "/api/items/\(itemId)"
            self.queryItems = hardDelete.map { [URLQueryItem(name: "hard", value: $0 ? "1" : "0")] }
        }

    }

    // MARK: Response

    public typealias Response = EmptyResponse

    public enum AudiobookshelfError: Error, Sendable {

        case notFound

        /// You do not have access to this library item, or you lack the required permission.
        case forbidden

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}
