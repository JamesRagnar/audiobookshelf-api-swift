/// A podcast library-item and episode pair for the batch endpoints on server 2.39.0+.
/// Requests must contain at least one pair, and pairs must be unique.
public struct PodcastEpisodeSelection: Encodable, Sendable {

    public let libraryItemId: String

    public let episodeId: String

    public init(libraryItemId: String, episodeId: String) {
        self.libraryItemId = libraryItemId
        self.episodeId = episodeId
    }

}
