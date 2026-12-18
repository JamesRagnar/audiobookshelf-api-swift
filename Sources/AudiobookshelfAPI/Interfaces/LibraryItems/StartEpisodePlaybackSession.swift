import Foundation
import RagnarNetworking

/// Start a playback session for a podcast episode.
public struct StartEpisodePlaybackSession: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/{libraryItemId}/play/{episodeId}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to start episode playback session.
        ///
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item (podcast).
        ///   - episodeId: The ID of the podcast episode.
        ///   - deviceInfo: Device information for this session.
        ///   - forceDirectPlay: Force direct play mode.
        ///   - forceTranscode: Force transcode mode.
        ///   - mediaPlayer: Media player identifier.
        ///   - supportedMimeTypes: MIME types supported by the client.
        public init(
            libraryItemId: String,
            episodeId: String,
            deviceInfo: StartPlaybackSession.Request.DeviceInfo? = nil,
            forceDirectPlay: Bool? = nil,
            forceTranscode: Bool? = nil,
            mediaPlayer: String? = nil,
            supportedMimeTypes: [String]? = nil
        ) {
            self.path = "/api/items/\(libraryItemId)/play/\(episodeId)"
            self.body = Payload(
                deviceInfo: deviceInfo,
                forceDirectPlay: forceDirectPlay,
                forceTranscode: forceTranscode,
                mediaPlayer: mediaPlayer,
                supportedMimeTypes: supportedMimeTypes
            )
        }
    }

    // MARK: - Response

    /// The result returned by ``StartEpisodePlaybackSession``.
    public typealias Response = PlaybackSession

    // MARK: - Errors

    /// Endpoint failures reported by ``StartEpisodePlaybackSession``.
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

extension StartEpisodePlaybackSession.Request {
    /// The JSON body encoded by ``StartEpisodePlaybackSession/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let deviceInfo: StartPlaybackSession.Request.DeviceInfo?
        let forceDirectPlay: Bool?
        let forceTranscode: Bool?
        let mediaPlayer: String?
        let supportedMimeTypes: [String]?
    }
}
