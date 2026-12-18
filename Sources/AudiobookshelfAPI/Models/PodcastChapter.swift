/// A chapter stored on a podcast episode.
///
/// Episode metadata updates accept a title and finite start without an ID or end. The server stores
/// those objects directly, so neither field can be required when decoding the episode. Positions
/// use seconds. Server 2.39.0+ accepts a zero start; earlier stable releases reject it on updates.
public struct PodcastChapter: Codable, Sendable {
    /// The chapter identifier, when supplied by the feed or stored update.
    public let id: Int?

    /// The chapter start position, in fractional seconds.
    public let start: Double

    /// The chapter end position, in fractional seconds, when supplied.
    public let end: Double?

    /// The chapter title.
    public let title: String

    /// Creates a podcast chapter, allowing an absent identifier or end position.
    public init(id: Int? = nil, start: Double, end: Double? = nil, title: String) {
        self.id = id
        self.start = start
        self.end = end
        self.title = title
    }
}
