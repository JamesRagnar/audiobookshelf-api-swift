import Foundation
import RagnarNetworking

/// This endpoint creates/updates your media progress for a library item or podcast episode.
/// Optional write fields are omitted when nil. Explicit zero and false values are transmitted.
/// Audio and ebook positions share a record with one completion state and aggregate timestamps.
/// On server 2.38.0+, inaccessible books or podcast episodes return 403. Pairing an episode
/// with a different library-item ID returns 400.
public struct PatchMediaProgress: Interface {
    // MARK: - Request

    /// Parameters for `PATCH /api/me/progress/{libraryItemID}`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .patch

        public let path: String

        public let queryItems: [URLQueryItem]? = nil

        public let headers: [String: String]? = nil

        public typealias Body = Payload

        public let body: Body

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to patch media progress.
        ///
        /// - Parameters:
        ///   - libraryItemID: The ID of the library item to create/update media progress for.
        ///   - episodeID: The ID of the podcast episode to create/update media progress for.
        ///   - duration: The total duration (in seconds) of the media.
        ///   - progress: Legacy completion fraction; it can differ from `currentTime / duration`.
        ///   - currentTime: The current time (in seconds) of your progress.
        ///   - isFinished: Whether the media is finished.
        ///   - hideFromContinueListening: Whether the media will be hidden from the "Continue Listening" shelf.
        ///   - ebookLocation: The ebook location for ebook progress.
        ///   - ebookProgress: The ebook completion fraction from 0 through 1.
        ///   - finishedAt: The time (in ms since POSIX epoch) when the user finished the media. The default will be
        ///     the server time if `isFinished` is true.
        ///   - createdAt: The time (in ms since POSIX epoch) when the media progress was created.
        ///   - lastUpdate: The time (in ms since POSIX epoch) when the media progress was last updated.
        ///   - markAsFinishedTimeRemaining: The completion threshold in nonnegative seconds.
        ///   - markAsFinishedPercentComplete: The completion threshold in percent, from 0 through 100.
        public init(
            libraryItemID: String,
            episodeID: String? = nil,
            duration: Float? = nil,
            progress: Float? = nil,
            currentTime: Float? = nil,
            isFinished: Bool? = nil,
            hideFromContinueListening: Bool? = nil,
            ebookLocation: String? = nil,
            ebookProgress: Float? = nil,
            finishedAt: Int? = nil,
            createdAt: Int? = nil,
            lastUpdate: Int? = nil,
            markAsFinishedTimeRemaining: Float? = nil,
            markAsFinishedPercentComplete: Float? = nil
        ) {
            var path = "/api/me/progress/\(libraryItemID)"
            if let episodeID {
                path += "/\(episodeID)"
            }
            self.path = path

            self.body = Payload(
                duration: duration,
                currentTime: currentTime,
                progress: progress,
                isFinished: isFinished,
                hideFromContinueListening: hideFromContinueListening,
                ebookLocation: ebookLocation,
                ebookProgress: ebookProgress,
                finishedAt: finishedAt,
                createdAt: createdAt,
                lastUpdate: lastUpdate,
                markAsFinishedTimeRemaining: markAsFinishedTimeRemaining,
                markAsFinishedPercentComplete: markAsFinishedPercentComplete
            )
        }
    }

    // MARK: - Response

    /// Successful completion; response bytes are ignored.
    public typealias Response = EmptyResponse

    // MARK: - Errors

    /// Endpoint failures reported by ``PatchMediaProgress``.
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
            // Invalid payload, including an episode paired with a different library-item ID.
            .code(400, .error(AudiobookshelfError.badRequest)),
            // On 2.38.0+, the book or podcast episode is inaccessible.
            .code(403, .error(AudiobookshelfError.forbidden)),
            // No library items or podcast episodes were found with the given IDs.
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}

extension PatchMediaProgress.Request {
    /// The JSON body encoded by ``PatchMediaProgress/Request``.
    public struct Payload: RequestBody, Encodable, Sendable {
        let duration: Float?

        let currentTime: Float?

        let progress: Float?

        let isFinished: Bool?

        let hideFromContinueListening: Bool?

        let ebookLocation: String?

        let ebookProgress: Float?

        let finishedAt: Int?

        let createdAt: Int?

        let lastUpdate: Int?

        let markAsFinishedTimeRemaining: Float?

        let markAsFinishedPercentComplete: Float?
    }
}
