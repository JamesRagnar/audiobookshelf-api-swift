import Foundation
import RagnarNetworking

/// Parse an OPML file to extract RSS feed URLs.
public struct ParseOPML: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/podcasts/opml/parse`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/podcasts/opml/parse"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to parse OPML.
        ///
        /// - Parameters:
        ///   - opmlText: The OPML XML content as a string.
        public init(opmlText: String) {
            self.body = Payload(opmlText: opmlText)
        }
    }

    // MARK: - Response

    /// The podcast feed entries parsed from the submitted OPML document.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The podcast entries parsed from the OPML document.
        public let feeds: [OPMLFeed]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``ParseOPML``.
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

extension ParseOPML.Request {
    /// The JSON body encoded by ``ParseOPML/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let opmlText: String
    }
}

extension ParseOPML {
    /// A podcast title and feed URL parsed from an OPML document.
    public struct OPMLFeed: Decodable, Sendable {
        /// The podcast title parsed from the OPML entry.
        public let title: String

        /// The podcast RSS feed URL.
        public let feedUrl: String
    }
}
