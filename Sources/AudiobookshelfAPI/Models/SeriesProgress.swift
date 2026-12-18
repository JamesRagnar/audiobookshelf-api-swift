/// The library items and listening progress associated with a series.
public struct SeriesProgress: Decodable, Sendable {
    /// The IDs of the library items in the series.
    public let libraryItemIds: [String]

    /// The IDs of the library items in the series that are finished.
    public let libraryItemIdsFinished: [String]

    /// Whether the series is finished.
    public let isFinished: Bool
}
