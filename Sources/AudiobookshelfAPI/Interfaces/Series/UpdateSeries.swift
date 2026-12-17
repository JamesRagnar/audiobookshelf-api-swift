//
//  UpdateSeries.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-24.
//

import Foundation
import RagnarNetworking

/// Update series metadata.
public struct UpdateSeries: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Update Series Request
        ///
        /// - Parameters:
        ///   - seriesId: The ID of the series to update.
        ///   - name: The new name of the series.
        ///   - description: The new description. An empty string clears it; null is ignored.
        /// At least one string field must be supplied.
        public init(
            seriesId: String,
            name: String? = nil,
            description: String? = nil
        ) {
            self.path = "/api/series/\(seriesId)"
            self.body = Payload(
                name: name,
                description: description
            )
        }

    }

    // MARK: Response

    public typealias Response = Series

    public enum AudiobookshelfError: Error, Sendable {

        /// Neither name nor description was supplied as a string.
        case badRequest

        case notFound

        /// You do not have the required permission.
        case forbidden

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

public extension UpdateSeries.Request {

    struct Payload: RequestBody, Encodable, Sendable {

        let name: String?

        let description: String?

    }

}
