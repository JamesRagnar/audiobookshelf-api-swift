import Foundation
import RagnarNetworking

/// Batch quick match library items to external metadata.
public struct BatchQuickMatchLibraryItems: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/batch/quickmatch`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String = "/api/items/batch/quickmatch"

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request for `POST /api/items/batch/quickmatch`.
        public init(
            libraryItemIds: [String],
            options: BatchQuickMatchLibraryItems.QuickMatchOptions? = nil
        ) {
            self.body = Payload(
                libraryItemIds: libraryItemIds,
                options: options
            )
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``BatchQuickMatchLibraryItems``.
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

extension BatchQuickMatchLibraryItems {
    /// Provider and replacement options for a batch metadata match.
    public struct QuickMatchOptions: Encodable, Sendable {
        /// The metadata provider identifier.
        public let provider: String?

        /// Legacy field ignored by the server. Use overrideDetails to replace metadata.
        public let overrideExistingMetadata: Bool?

        /// Whether matching may replace the existing cover.
        public let overrideCover: Bool?

        /// Whether matching may replace existing metadata.
        public let overrideDetails: Bool?

        /// Creates matching options; nil fields leave the corresponding option unspecified.
        public init(
            provider: String? = nil,
            overrideExistingMetadata: Bool? = nil,
            overrideCover: Bool? = nil,
            overrideDetails: Bool? = nil
        ) {
            self.provider = provider
            self.overrideExistingMetadata = overrideExistingMetadata
            self.overrideCover = overrideCover
            self.overrideDetails = overrideDetails
        }
    }
}

extension BatchQuickMatchLibraryItems.Request {
    /// The JSON body encoded by ``BatchQuickMatchLibraryItems/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let libraryItemIds: [String]

        let options: BatchQuickMatchLibraryItems.QuickMatchOptions?
    }
}
