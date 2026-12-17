/// Session chapters selected by the containing playback session's `mediaType`.
public enum PlaybackChapters: Sendable {

    case book([BookChapter])

    case podcast([PodcastChapter])

}
