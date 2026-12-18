import Foundation
import RagnarNetworking

/// Update series metadata.
public struct UpdateSeries: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/series/{seriesId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to update series.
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

    // MARK: - Response

    /// The result returned by ``UpdateSeries``.
    public typealias Response = Series

    // MARK: - Errors

    /// Endpoint failures reported by ``UpdateSeries``.
    public enum AudiobookshelfError: Error, Sendable {
        /// Neither name nor description was supplied as a string (HTTP 400).
        case badRequest

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound

        /// You do not have the required permission (HTTP 403).
        case forbidden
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

extension UpdateSeries.Request {
    /// The JSON body encoded by ``UpdateSeries/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let name: String?

        let description: String?
    }
}
