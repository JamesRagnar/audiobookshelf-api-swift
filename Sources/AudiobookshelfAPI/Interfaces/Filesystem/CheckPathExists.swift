import Foundation
import RagnarNetworking

/// Check if a directory path exists within a library folder.
public struct CheckPathExists: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/filesystem/pathexists`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/filesystem/pathexists"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to check whether a path exists.
        ///
        /// - Parameters:
        ///   - directory: The relative path to check.
        ///   - folderPath: The library folder path.
        public init(
            directory: String,
            folderPath: String
        ) {
            self.body = Payload(directory: directory, folderPath: folderPath)
        }
    }

    // MARK: - Response

    /// Path existence and an associated library-item title when available.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// Whether the requested filesystem path exists.
        public let exists: Bool

        /// The associated library-item title, when one is returned.
        public let libraryItemTitle: String?
    }

    // MARK: - Errors

    /// Endpoint failures reported by ``CheckPathExists``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// The server could not complete its filesystem or library-folder lookup (2.39.0+) (HTTP 500).
        case internalError
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(400, .error(AudiobookshelfError.badRequest)),
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound)),
            .code(500, .error(AudiobookshelfError.internalError))
        ]
    )
}

extension CheckPathExists.Request {
    /// The JSON body encoded by ``CheckPathExists/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let directory: String

        let folderPath: String
    }
}
