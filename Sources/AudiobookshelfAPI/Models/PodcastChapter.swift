/// A chapter stored on a podcast episode.
///
/// Episode metadata updates accept a title and finite start without an ID or end. The server stores
/// those objects directly, so neither field can be required when decoding the episode. Positions
/// use seconds. Server 2.39.0+ accepts a zero start; earlier stable releases reject it on updates.
public struct PodcastChapter: Codable, Sendable {

    public let id: Int?

    public let start: Double

    public let end: Double?

    public let title: String

    public init(id: Int? = nil, start: Double, end: Double? = nil, title: String) {
        self.id = id
        self.start = start
        self.end = end
        self.title = title
    }

}
