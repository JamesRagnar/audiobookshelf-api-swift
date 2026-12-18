import Foundation
import RagnarNetworking

/// Get HLS stream file (playlist or segment).
public struct GetHLSStreamFile: Interface {
    // MARK: - Request

    /// Parameters for `GET /hls/{streamId}/{file}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = nil

        /// Creates a request to retrieve HLS stream file.
        ///
        /// - Parameters:
        ///   - streamId: The stream ID (UUID).
        ///   - file: The filename (must end with .ts or .m3u8).
        public init(streamId: String, file: String) {
            self.path = "/hls/\(streamId)/\(file)"
        }
    }

    // MARK: - Response

    /// The raw file bytes returned by the server.
    public typealias Response = Data

    // MARK: - Errors

    /// Endpoint failures reported by ``GetHLSStreamFile``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The server rejected the request data (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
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
