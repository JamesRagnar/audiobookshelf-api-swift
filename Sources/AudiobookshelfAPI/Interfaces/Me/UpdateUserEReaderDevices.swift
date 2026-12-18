import Foundation
import RagnarNetworking

/// Update the authenticated user's e-reader devices for sending ebooks.
/// User-scoped updates require `availabilityOption` to be `specificUsers` and
/// `users` to contain exactly the authenticated user's ID.
/// On server 2.39.0+, the create e-reader permission is required; otherwise HTTP 403 is returned.
public struct UpdateUserEReaderDevices: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/me/ereader-devices`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/me/ereader-devices"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update user e-reader devices.
        ///
        /// - Parameter devices: Array of e-reader device configurations
        public init(devices: [EReaderDevice]) {
            self.body = Payload(ereaderDevices: devices)
        }
    }

    // MARK: - Response

    /// The user's ebook email destinations after updating access.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The eReader devices now accessible to the authenticated user.
        public let ereaderDevices: [EReaderDevice]
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateUserEReaderDevices``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The server denies this operation for the authenticated user (2.39.0+) (HTTP 403).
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

extension UpdateUserEReaderDevices.Request {
    /// The JSON body encoded by ``UpdateUserEReaderDevices/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let ereaderDevices: [EReaderDevice]
    }
}
