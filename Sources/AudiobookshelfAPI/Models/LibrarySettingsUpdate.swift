/// A partial library-settings write. Nil properties omit their keys.
///
/// Media-inapplicable settings are ignored. Metadata source names remain open strings:
/// `folderStructure`, `audioMetatags`, `nfoFile`, `txtFiles`, `opfFile` and `absMetadata`.
public struct LibrarySettingsUpdate: Encodable, Sendable {
    /// Cover shape: 0 for rectangular covers, 1 for square covers.
    public let coverAspectRatio: Int?

    /// Whether the library filesystem watcher is disabled.
    public let disableWatcher: Bool?

    /// Whether to skip metadata matching for books that already have an ASIN.
    public let skipMatchingMediaWithAsin: Bool?

    /// Whether to skip metadata matching for books that already have an ISBN.
    public let skipMatchingMediaWithIsbn: Bool?

    /// Whether to hide ebook-only items in a book library.
    public let audiobooksOnly: Bool?

    /// Whether EPUB scripted content is allowed in a book library.
    public let epubsAllowScriptedContent: Bool?

    /// Whether to hide series containing only one book.
    public let hideSingleBookSeries: Bool?

    /// Whether Continue Series includes only later books in a series.
    public let onlyShowLaterBooksInContinueSeries: Bool?

    /// Ordered metadata sources for books; an empty array explicitly empties the list.
    public let metadataPrecedence: [String]?

    /// The automatic scan cron expression; explicit null disables scanning during update.
    /// Creation ignores null/empty and keeps its default.
    public let autoScanCronExpression: NullableUpdate<String>?

    /// The podcast search region; updates accept explicit null, while creation ignores null or empty values.
    public let podcastSearchRegion: NullableUpdate<String>?

    /// The completion threshold in percent (0...100); explicit null clears it.
    public let markAsFinishedPercentComplete: NullableUpdate<Double>?

    /// The completion threshold in nonnegative seconds; explicit null clears it.
    public let markAsFinishedTimeRemaining: NullableUpdate<Double>?

    /// Creates a partial update, or supplies settings for library creation.
    ///
    /// Omitted values preserve existing settings during update and use server defaults during creation.
    /// Use ``NullableUpdate/null`` only for the property-specific clearing behavior documented above.
    public init(
        coverAspectRatio: Int? = nil,
        disableWatcher: Bool? = nil,
        skipMatchingMediaWithAsin: Bool? = nil,
        skipMatchingMediaWithIsbn: Bool? = nil,
        audiobooksOnly: Bool? = nil,
        epubsAllowScriptedContent: Bool? = nil,
        hideSingleBookSeries: Bool? = nil,
        onlyShowLaterBooksInContinueSeries: Bool? = nil,
        metadataPrecedence: [String]? = nil,
        autoScanCronExpression: NullableUpdate<String>? = nil,
        podcastSearchRegion: NullableUpdate<String>? = nil,
        markAsFinishedPercentComplete: NullableUpdate<Double>? = nil,
        markAsFinishedTimeRemaining: NullableUpdate<Double>? = nil
    ) {
        self.coverAspectRatio = coverAspectRatio
        self.disableWatcher = disableWatcher
        self.skipMatchingMediaWithAsin = skipMatchingMediaWithAsin
        self.skipMatchingMediaWithIsbn = skipMatchingMediaWithIsbn
        self.audiobooksOnly = audiobooksOnly
        self.epubsAllowScriptedContent = epubsAllowScriptedContent
        self.hideSingleBookSeries = hideSingleBookSeries
        self.onlyShowLaterBooksInContinueSeries = onlyShowLaterBooksInContinueSeries
        self.metadataPrecedence = metadataPrecedence
        self.autoScanCronExpression = autoScanCronExpression
        self.podcastSearchRegion = podcastSearchRegion
        self.markAsFinishedPercentComplete = markAsFinishedPercentComplete
        self.markAsFinishedTimeRemaining = markAsFinishedTimeRemaining
    }
}
