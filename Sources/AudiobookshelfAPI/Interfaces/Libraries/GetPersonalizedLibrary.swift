//
//  GetPersonalizedLibrary.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-22.
//

import Foundation
import RagnarNetworking

/// This endpoint returns a library's personalized view for home page display.
public struct GetPersonalizedLibrary: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public enum Include: String {

            /// Admin/book share context on 2.26.0+; detail requires expanded=true.
            /// Inclusion is not guaranteed on every entity/shelf variant.
            case share

            case rssfeed

        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Get Personalized Library Request
        ///
        /// - Parameters:
        ///   - libraryID: The ID of the library.
        ///   - limit: Limit the number of items in each 'shelf' of the response.
        ///   - include: A comma separated list of what to include with the library items.
        public init(
            libraryID: String,
            limit: Int? = nil,
            include: Set<Include>? = nil
        ) {
            self.path = "/api/libraries/\(libraryID)/personalized"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("limit", limit?.description)
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems
        }

    }

    // MARK: Response

    public typealias Response = [Shelf]

    public enum AudiobookshelfError: Error, Sendable {

        /// The `limit` or `page` query parameter was not a non-negative integer.
        case badRequest

        /// You do not have access to this library.
        case forbidden

        case notFound

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            /// The user cannot access the library, or no library with the provided ID exists.
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}

public extension GetPersonalizedLibrary {

    struct Shelf: Decodable, Sendable {

        /// The ID of the shelf.
        public let id: String

        /// The label of the shelf.
        public let label: String

        /// The label string key of the shelf, for internationalization purposes.
        public let labelStringKey: String

        /// The type of items the shelf represents.
        public let type: ShelfType

        /// The entities to be displayed on the shelf.
        public let entities: [Entity]

        /// The category of the shelf.
        public let category: String?

        enum CodingKeys: CodingKey {
            case id
            case label
            case labelStringKey
            case type
            case entities
            case category
        }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.id = try container.decode(String.self, forKey: .id)
            self.label = try container.decode(String.self, forKey: .label)
            self.labelStringKey = try container.decode(String.self, forKey: .labelStringKey)
            self.type = try container.decode(ShelfType.self, forKey: .type)
            self.category = try container.decodeIfPresent(String.self, forKey: .category)

            switch type {
            case .book, .podcast, .episode:
                let libraryItems = try container.decode([LibraryItem].self, forKey: .entities)
                self.entities = libraryItems.map { .libraryItem($0) }

            case .series:
                let libraryItems = try container.decode([Series].self, forKey: .entities)
                self.entities = libraryItems.map { .series($0) }

            case .authors:
                let libraryItems = try container.decode([Author].self, forKey: .entities)
                self.entities = libraryItems.map { .author($0) }
            }
        }
    }

    enum Entity: Decodable, Sendable {

        public var id: String {
            switch self {
            case .libraryItem(let item):
                return item.id

            case .series(let series):
                return series.id

            case .author(let author):
                return author.id
            }
        }

        case libraryItem(LibraryItem)

        case series(Series)

        case author(Author)

    }

    enum ShelfType: String, Decodable, Sendable {

        case book

        case series

        case authors

        case episode

        case podcast

    }

}
