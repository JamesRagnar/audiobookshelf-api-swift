/// A podcast library-item and episode pair for the batch endpoints on server 2.39.0+.
/// Requests must contain at least one pair, and pairs must be unique.
public struct PodcastEpisodeSelection: Encodable, Sendable {
    /// The podcast library-item identifier.
    public let libraryItemId: String

    /// The podcast episode identifier.
    public let episodeId: String

    /// Selects an episode by its containing podcast library item and episode identifier.
    public init(libraryItemId: String, episodeId: String) {
        self.libraryItemId = libraryItemId
        self.episodeId = episodeId
    }
}
