import Foundation
import RagnarNetworking

/// Send an ebook to an eReader device via email.
public struct SendEbookToDevice: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/emails/send-ebook-to-device`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/emails/send-ebook-to-device"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to send ebook to device.
        ///
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item containing the ebook.
        ///   - deviceName: The name of the eReader device to send to.
        public init(
            libraryItemId: String,
            deviceName: String
        ) {
            self.body = Payload(libraryItemId: libraryItemId, deviceName: deviceName)
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``SendEbookToDevice``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension SendEbookToDevice.Request {
    /// The JSON body encoded by ``SendEbookToDevice/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemId: String

        let deviceName: String
    }
}
