//
//  EncodeLibraryItemM4B.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Encode an audiobook to M4B format.
public struct EncodeLibraryItemM4B: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        /// Retained for source compatibility; server options are read from the query.
        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        public init(
            itemId: String,
            bitrate: String? = nil,
            codec: String? = nil,
            channels: Int? = nil
        ) {
            self.path = "/api/tools/item/\(itemId)/encode-m4b"
            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("bitrate", bitrate)
            queryItems.appendIfPresent("codec", codec)
            queryItems.appendIfPresent("channels", channels?.description)
            self.queryItems = queryItems.isEmpty ? nil : queryItems
            self.body = Payload(
                bitrate: bitrate,
                codec: codec,
                channels: channels
            )
        }

    }

    // MARK: Response

    public typealias Response = EmptyResponse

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

public extension EncodeLibraryItemM4B.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let bitrate: String?

        let codec: String?

        let channels: Int?

    }

}
