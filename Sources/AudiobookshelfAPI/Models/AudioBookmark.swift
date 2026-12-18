/// A bookmark at an audio position within a library item.
public struct AudioBookmark: Decodable, Sendable {
    /// The ID of the library item the bookmark is for.
    public let libraryItemId: String

    /// The title of the bookmark.
    public let title: String

    /// The time (in seconds) the bookmark is at in the book.
    public let time: Double

    /// The time (in ms since POSIX epoch) when the bookmark was created.
    public let createdAt: Int
}
