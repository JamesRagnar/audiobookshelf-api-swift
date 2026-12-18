/// A playable audio track with its position in the media timeline.
public struct AudioTrack: Codable, Sendable {
    /// The index of the audio track.
    public let index: Int

    /// When in the audio file (in seconds) the track starts.
    ///
    /// - Warning: Unreliable for every track following one with a null ``duration``. The server
    ///   accumulates offsets with `startOffset += track.duration`, where a null adds zero.
    public let startOffset: Float

    /// The length (in seconds) of the audio track. Null when ffprobe could not report one for the
    /// source audio file.
    ///
    /// A null also shifts the ``startOffset`` of every later track and shortens the media's total
    /// duration. When another track follows a null-duration track, later offsets do not describe
    /// a complete timeline. For a single or final track, preceding offsets remain intact.
    /// Applications determine how to handle unavailable duration information.
    public let duration: Float?

    /// The filename of the audio file the audio track belongs to.
    public let title: String

    /// The URL path of the audio file.
    public let contentUrl: String

    /// The MIME type of the audio file.
    public let mimeType: String

    /// The codec of the audio file.
    public let codec: String?

    /// The metadata of the audio file.
    public let metadata: FileMetadata?
}
