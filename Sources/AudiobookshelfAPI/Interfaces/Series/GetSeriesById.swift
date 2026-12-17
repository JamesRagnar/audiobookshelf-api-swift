//
//  GetSeriesById.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-21.
//

import Foundation
import RagnarNetworking

/// Get a single series by ID.
/// The server deprecates this route in favor of a library-scoped series lookup.
public struct GetSeriesById: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public enum Include: String {

            case progress

            case rssFeed = "rssfeed"

        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Get Series by ID Request
        ///
        /// - Parameters:
        ///   - seriesID: The ID of the series.
        ///   - include: Optional includes (progress, rssfeed).
        public init(
            seriesID: String,
            include: Set<Include>? = nil
        ) {
            path = "/api/series/\(seriesID)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("include", include?.joined())
            self.queryItems = queryItems
        }

    }

    // MARK: Response

    public typealias Response = Series

    public enum AudiobookshelfError: Error, Sendable {

        case notFound

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            /// The series does not exist or contains no books accessible to the caller.
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )

}
