import Foundation
import RagnarNetworking

/// Start a playback session for a book.
public struct StartPlaybackSession: Interface {
    // MARK: - Request

    /// Parameters for `POST /api/items/{libraryItemId}/play`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .post

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to start playback session.
        ///
        /// - Parameters:
        ///   - libraryItemId: The ID of the library item.
        ///   - deviceInfo: Device information for this session.
        ///   - forceDirectPlay: Force direct play mode.
        ///   - forceTranscode: Force transcode mode.
        ///   - mediaPlayer: Media player identifier.
        ///   - supportedMimeTypes: MIME types supported by the client.
        public init(
            libraryItemId: String,
            deviceInfo: DeviceInfo? = nil,
            forceDirectPlay: Bool? = nil,
            forceTranscode: Bool? = nil,
            mediaPlayer: String? = nil,
            supportedMimeTypes: [String]? = nil
        ) {
            self.path = "/api/items/\(libraryItemId)/play"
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

    /// The result returned by ``StartPlaybackSession``.
    public typealias Response = PlaybackSession

    // MARK: - Errors

    /// Endpoint failures reported by ``StartPlaybackSession``.
    public enum AudiobookshelfError: Error, Sendable {
        /// The caller lacks access or permission for this operation (HTTP 403).
        case forbidden

        /// The requested resource is missing or unavailable to the caller (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension StartPlaybackSession.Request {
    /// The JSON body encoded by ``StartPlaybackSession/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let deviceInfo: DeviceInfo?
        let forceDirectPlay: Bool?
        let forceTranscode: Bool?
        let mediaPlayer: String?
        let supportedMimeTypes: [String]?
    }

    /// Application and device details attached to a new playback session.
    public struct DeviceInfo: Encodable, Sendable {
        /// The application-supplied identifier for the playback device.
        public let deviceId: String?

        /// The version of the client application.
        public let clientVersion: String?

        /// Transmitted for compatibility; the server derives deviceName instead.
        public let deviceName: String?

        /// Transmitted for compatibility; the server uses User-Agent instead.
        public let browserName: String?

        /// Transmitted for compatibility; the server uses User-Agent instead.
        public let osName: String?

        /// Transmitted for compatibility; the server uses User-Agent instead.
        public let osVersion: String?

        /// The device manufacturer.
        public let manufacturer: String?

        /// The device model.
        public let model: String?

        /// The device operating-system or SDK version.
        public let sdkVersion: String?

        /// The name of the client application.
        public let clientName: String?

        /// Creates playback device details, omitting unspecified fields.
        public init(
            deviceId: String? = nil,
            clientVersion: String? = nil,
            deviceName: String? = nil,
            browserName: String? = nil,
            osName: String? = nil,
            osVersion: String? = nil,
            manufacturer: String? = nil,
            model: String? = nil,
            sdkVersion: String? = nil,
            clientName: String? = nil
        ) {
            self.deviceId = deviceId
            self.clientVersion = clientVersion
            self.deviceName = deviceName
            self.browserName = browserName
            self.osName = osName
            self.osVersion = osVersion
            self.manufacturer = manufacturer
            self.model = model
            self.sdkVersion = sdkVersion
            self.clientName = clientName
        }
    }
}
