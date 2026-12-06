//
//  MatchLibraryItem.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Match a library item with external metadata provider.
public struct MatchLibraryItem: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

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

    // MARK: Response

    public typealias Response = MatchResult

    public enum AudiobookshelfError: Error, Sendable {

        case badRequest

        case forbidden

        case notFound

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}

public extension MatchLibraryItem {

    struct MatchResult: Decodable, Sendable, InterfaceResponse {

        public let updated: Bool?

        public let libraryItem: LibraryItem?

        public let warning: String?

    }

}

public extension MatchLibraryItem.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let provider: String

        let title: String?

        let author: String?

        let isbn: String?

        let asin: String?

        let overrideCover: Bool?

        let overrideDetails: Bool?

    }

}
