/// A scanned file belonging to a library item.
public struct LibraryFile: Decodable, Sendable {
    /// The inode of the library file.
    public let ino: String

    /// The metadata for the library file.
    public let metadata: FileMetadata

    /// The time (in ms since POSIX epoch) when the library file was added.
    public let addedAt: Int

    /// The time (in ms since POSIX epoch) when the library file was last updated.
    public let updatedAt: Int

    /// The type of file that the library file is (audio, image, etc.).
    public let fileType: String

    /// Whether the file is supplementary (e.g., PDF, cover art).
    public let isSupplementary: Bool?
}
