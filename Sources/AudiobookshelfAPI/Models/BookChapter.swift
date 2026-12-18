/// A book chapter with an identifier and required start and end positions.
public struct BookChapter: Codable, Sendable {
    /// The ID of the book chapter.
    public let id: Int

    /// When in the book (in seconds) the chapter starts.
    public let start: Float

    /// When in the book (in seconds) the chapter ends.
    public let end: Float

    /// The title of the chapter.
    public let title: String

    /// Creates a chapter with start and end positions in fractional seconds.
    public init(id: Int, start: Float, end: Float, title: String) {
        self.id = id
        self.start = start
        self.end = end
        self.title = title
    }
}
