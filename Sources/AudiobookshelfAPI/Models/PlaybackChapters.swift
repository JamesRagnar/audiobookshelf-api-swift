/// Session chapters selected by the containing playback session's `mediaType`.
public enum PlaybackChapters: Sendable {
    /// Book chapters with required identifiers and end positions.
    case book([BookChapter])

    /// Podcast chapters whose identifiers and end positions may be absent.
    case podcast([PodcastChapter])
}
