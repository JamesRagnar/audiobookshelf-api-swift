/// A playlist entry identifying a library item and, for podcasts, an episode.
public struct PlaylistItem: Decodable, Sendable {
    /// The ID of the library item the playlist item is for.
    public let libraryItemId: String

    /// The ID of the podcast episode the playlist item is for.
    public let episodeId: String?

    // MARK: - Playlist Item Expanded

    /// The podcast episode the playlist item is for. Will only exist if episodeId is not null.
    /// - Note: Playlist Item Expanded - Added Attribute
    public let episode: PodcastEpisode?

    /// The library item the playlist item is for. Will be Library Item Minified if episodeId is not null.
    /// - Note: Playlist Item Expanded - Added Attribute
    public let libraryItem: LibraryItem?
}
