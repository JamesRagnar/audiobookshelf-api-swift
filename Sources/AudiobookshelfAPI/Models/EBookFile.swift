/// An ebook file identified by its filesystem inode.
public struct EBookFile: Decodable, Sendable {
    /// The inode of the ebook file.
    public let ino: String

    /// The metadata of the ebook file.
    public let metadata: FileMetadata

    /// The ebook format of the ebook file.
    public let ebookFormat: String

    /// The time (in ms since POSIX epoch) when the library file was added.
    public let addedAt: Int

    /// The time (in ms since POSIX epoch) when the library file was last updated.
    public let updatedAt: Int
}
