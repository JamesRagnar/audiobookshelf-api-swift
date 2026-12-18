/// An ordered playlist of library items and optional podcast episodes.
public struct Playlist: Decodable, Sendable {
    /// The ID of the playlist.
    public let id: String

    /// The ID of the library the playlist belongs to.
    public let libraryId: String

    /// The ID of the user the playlist belongs to.
    public let userId: String

    /// The playlist's name.
    public let name: String?

    /// The playlist's description.
    public let description: String?

    /// The items in the playlist.
    /// - Note: Only present in expanded responses (Playlist Expanded)
    /// - Note: Playlist Expanded - items is Array of PlaylistItem Expanded
    public let items: [PlaylistItem]?

    /// The time (in ms since POSIX epoch) when the playlist was last updated.
    public let lastUpdate: Int

    /// The time (in ms since POSIX epoch) when the playlist was created.
    public let createdAt: Int
}
