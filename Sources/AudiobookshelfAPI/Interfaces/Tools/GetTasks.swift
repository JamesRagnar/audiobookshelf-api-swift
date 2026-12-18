import Foundation
import RagnarNetworking

/// Get all running tasks.
public struct GetTasks: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/tasks`.
    public struct Request: InterfaceRequest {
        public let method: RequestMethod = .get

        public let path: String = "/api/tasks"

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve tasks.
        ///
        /// - Parameters:
        ///   - includeQueue: Whether to include queued task data.
        public init(includeQueue: Bool = false) {
            var queryItems: [URLQueryItem] = []
            if includeQueue {
                queryItems.append(URLQueryItem(name: "include", value: "queue"))
            }
            self.queryItems = queryItems.isEmpty ? nil : queryItems
        }
    }

    // MARK: - Response

    /// Running tasks and optional pending task queues.
    public struct Response: Decodable, Sendable, InterfaceResponse {
        /// The currently running background tasks.
        public let tasks: [BackgroundTask]

        /// Pending task queues, when included by the server.
        public let queuedTaskData: QueuedTaskData?
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200)
    )
}

extension GetTasks {
    /// Task queues that have not yet started processing.
    public struct QueuedTaskData: Decodable, Sendable {
        /// Queued metadata embedding tasks.
        public let embedMetadata: [EmbedMetadataTask]
    }

    /// A library item waiting for metadata embedding.
    public struct EmbedMetadataTask: Decodable, Sendable {
        /// The ID of the library item.
        public let libraryItemId: String

        /// The directory path of the library item.
        public let libraryItemDir: String?

        /// The ID of the user who queued the task.
        public let userId: String?

        /// The cover path for the library item.
        public let coverPath: String?

        /// The total duration of the audio content.
        public let duration: Double?

        /// File descriptors for queued embedding work, including server cache paths.
        public let audioFiles: [JSONValue]?

        /// FFmpeg metadata keys depend on the library item's metadata.
        public let metadataObject: [String: JSONValue]?

        /// The server-side directory used for temporary task files.
        public let itemCachePath: String?

        /// Chapters selected for embedding; null for multiple files unless forced.
        public let chapters: [BookChapter]?

        /// Common MIME type, or null when the task combines different types.
        public let mimeType: String?

        /// Effective forceEmbedChapters and backupFiles flags.
        public let options: [String: Bool]?
    }
}
