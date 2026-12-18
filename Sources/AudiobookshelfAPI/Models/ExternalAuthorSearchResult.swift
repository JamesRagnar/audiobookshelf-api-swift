/// An author match from an external metadata provider.
public struct ExternalAuthorSearchResult: Decodable, Sendable {
    /// The name of the author.
    public let name: String

    /// A description of the author.
    public let description: String?

    /// The author's image URL.
    ///
    /// - Note: The server sends this as `image`, not `imageUrl`.
    public let image: String?

    /// The ASIN of the author.
    public let asin: String?
}
