import Foundation
import RagnarNetworking

/// Update the list of eReader devices for sending ebooks.
public struct UpdateEReaderDevices: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/emails/ereader-devices`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/emails/ereader-devices"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update ereader devices.
        ///
        /// - Parameters:
        ///   - devices: Array of eReader devices with name and email.
        public init(devices: [EReaderDevice]) {
            self.body = Payload(ereaderDevices: devices)
        }
    }

    // MARK: - Response

    /// The server-wide ebook email destinations after replacement.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The available ebook email destinations.
        public let ereaderDevices: [EReaderDevice]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateEReaderDevices``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// Returned instead of 403 when the user is not an admin (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension UpdateEReaderDevices.Request {
    /// The JSON body encoded by ``UpdateEReaderDevices/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let ereaderDevices: [EReaderDevice]
    }
}
