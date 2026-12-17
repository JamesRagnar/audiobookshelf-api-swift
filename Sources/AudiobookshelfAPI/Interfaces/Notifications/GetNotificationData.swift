//
//  GetNotificationData.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2026-01-28.
//

import Foundation
import RagnarNetworking

/// Get notification event definitions and metadata.
public struct GetNotificationData: Interface {

    // MARK: Request

    public struct Request: InterfaceRequest {

        public let method: RequestMethod = .get

        public let path: String = "/api/notificationdata"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        public init() {}

    }

    // MARK: Response

    public struct Response: Decodable, Sendable, InterfaceResponse {

        public let events: [NotificationEvent]

    }

    public enum AudiobookshelfError: Error, Sendable {

        /// Only admins may manage notifications.
        case forbidden

    }

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden))
        ]
    )

}

public extension GetNotificationData {

    struct NotificationEvent: Decodable, Sendable {

        public let name: String

        public let requiresLibrary: Bool

        public let libraryMediaType: String?

        public let description: String

        public let descriptionKey: String

        public let variables: [String]

        public let defaults: NotificationDefaults

        /// Server examples contain both strings and numeric failure counts.
        public let testData: [String: JSONValue]

    }

    struct NotificationDefaults: Decodable, Sendable {

        public let title: String

        public let body: String

    }

}
