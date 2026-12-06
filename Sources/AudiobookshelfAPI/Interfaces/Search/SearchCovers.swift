//
//  SearchCovers.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2025-01-27.
//

import Foundation
import RagnarNetworking

/// Search for cover images from metadata providers.
public struct SearchCovers: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .get

        public let path: String = "/api/search/covers"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// - Parameters:
        ///   - title: Required title or podcast search term.
        ///   - author: Optional book author.
        ///   - provider: Book metadata provider. The server defaults to `google`.
        ///   - podcast: Search podcast covers when true; provider and author do not affect that lookup.
        public init(
            title: String,
            author: String? = nil,
            provider: String? = nil,
            podcast: Bool = false
        ) {
            var items = [URLQueryItem(name: "title", value: title)]
            items.appendIfPresent("author", author)
            items.appendIfPresent("provider", provider)
            if podcast {
                items.append(URLQueryItem(name: "podcast", value: "1"))
            }
            self.queryItems = items
        }
    }

    // MARK: Response

    public enum AudiobookshelfError: Error, Sendable {
        case badRequest
        case internalError
    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

public extension SearchCovers {

    struct Response: Decodable, Sendable, InterfaceResponse {

        /// Cover URLs returned directly by the metadata providers.
        /// Null for an empty podcast title on server 2.31.0 and later.
        public let results: [String]?

    }

}
