import RagnarSocketIO

/// The transcode stream has produced enough segments for playback to begin.
///
/// Sent to the stream owner. Direct-play sessions do not create a transcode stream.
///
/// Emitted once per stream, after the first several segments are written or, for short items, when
/// transcoding finishes first.
public struct StreamOpenEvent: SocketEvent {
    public static let name = "stream_open"

    public typealias Schema = AudiobookshelfAPI.Stream
}

/// The owner's transcode stream was closed without an error.
///
/// The payload is the stream ID on its own, not an object.
public struct StreamClosedEvent: SocketEvent {
    public static let name = "stream_closed"

    public typealias Schema = String
}

/// A transcode progress update sent to the stream owner.
///
/// Emitted with zeroed values when the transcode loop starts, then every two seconds until
/// transcoding completes.
public struct StreamProgressEvent: SocketEvent {
    public static let name = "stream_progress"

    public typealias Schema = StreamProgress
}

/// Transcoding finished and the whole stream is available to its owner.
public struct StreamReadyEvent: SocketEvent {
    public static let name = "stream_ready"

    public typealias Schema = SocketEmptyBody
}

/// An HLS stream was reset because the requested segment fell outside the transcoded range.
///
/// - Note: Broadcast to every client rather than only the stream's owner. Match ``Body/streamId``
///   against the active stream before acting on it.
public struct StreamResetEvent: SocketEvent {
    public static let name = "stream_reset"

    public typealias Schema = Body
}

extension StreamResetEvent {
    /// The stream identifier and replacement transcode start position.
    public struct Body: Decodable, Sendable {
        /// The new start time (in seconds) of the stream.
        public let startTime: Float

        /// The ID of the stream being reset.
        public let streamId: String
    }
}

/// The owner's transcode stream was closed because transcoding failed.
///
/// Closing the stream does not close the playback session, so no session event follows.
///
/// - Note: An intentional `SIGKILL` of the ffmpeg process emits neither this nor
///   ``StreamClosedEvent``. That case surfaces as subsequent segment requests returning 404.
public struct StreamErrorEvent: SocketEvent {
    public static let name = "stream_error"

    public typealias Schema = Body
}

extension StreamErrorEvent {
    /// The identifier and failure message of a transcode stream.
    public struct Body: Decodable, Sendable {
        /// The ID of the stream where the error occurred.
        public let id: String

        /// The error's message.
        public let error: String
    }
}
