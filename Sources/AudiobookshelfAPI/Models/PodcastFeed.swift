/// A parsed podcast feed with metadata and available episodes.
public struct PodcastFeed: Decodable, Sendable {
    /// The podcast's metadata from the feed.
    public let metadata: PodcastFeedMetadata

    /// The podcast's episodes from the feed.
    /// - Note: Podcast Feed Minified - Removed Attribute
    public let episodes: [PodcastFeedEpisode]?

    // MARK: - Podcast Feed Minified

    /// The number of episodes the podcast has.
    /// - Note: Podcast Feed Minified - Added Attribute
    public let numEpisodes: Int?
}
