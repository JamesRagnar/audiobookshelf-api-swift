import RagnarSocketIO

/// Cover search result streamed to client.
/// Streaming cover-search contract requires server 2.30.0+.
public struct CoverSearchResult: SocketEvent {
    public static let name = "cover_search_result"

    public typealias Schema = CustomResponse
}

extension CoverSearchResult {
    /// One provider's cover URLs and result count for a search.
    public struct CustomResponse: Decodable, Sendable {
        /// The unique request ID for this search.
        public let requestId: String

        /// Cover image URLs returned by this provider.
        public let covers: [String]

        /// Number of covers in this provider result.
        public let total: Int

        /// The first cover, when present. Prefer `covers` to consume the entire provider result.
        public var cover: String? { covers.first }

        /// The source provider name.
        public let provider: String
    }
}

/// Cover search operation completed.
/// Streaming cover-search contract requires server 2.30.0+.
public struct CoverSearchComplete: SocketEvent {
    public static let name = "cover_search_complete"

    public typealias Schema = CustomResponse
}

extension CoverSearchComplete {
    /// The correlation identifier of a completed cover search.
    public struct CustomResponse: Decodable, Sendable {
        /// The unique request ID for this search.
        public let requestId: String
    }
}

/// Cover search error occurred.
/// Streaming cover-search contract requires server 2.30.0+.
public struct CoverSearchError: SocketEvent {
    public static let name = "cover_search_error"

    public typealias Schema = CustomResponse
}

extension CoverSearchError {
    /// A cover-search failure with optional request correlation.
    public struct CustomResponse: Decodable, Sendable {
        /// Request ID, omitted when rejecting a request that supplied no ID.
        public let requestId: String?

        /// Error message.
        public let error: String
    }
}

/// Cover search provider-specific error.
/// Streaming cover-search contract requires server 2.30.0+.
public struct CoverSearchProviderError: SocketEvent {
    public static let name = "cover_search_provider_error"

    public typealias Schema = CustomResponse
}

extension CoverSearchProviderError {
    /// A provider-specific cover-search failure.
    public struct CustomResponse: Decodable, Sendable {
        /// The unique request ID for this search.
        public let requestId: String

        /// Provider name that failed.
        public let provider: String

        /// Error message; the server manager's outer failure callback can omit this argument.
        public let error: String?
    }
}

/// Cover search cancelled by user.
/// Streaming cover-search contract requires server 2.30.0+.
public struct CoverSearchCancelled: SocketEvent {
    public static let name = "cover_search_cancelled"

    public typealias Schema = CustomResponse
}

extension CoverSearchCancelled {
    /// The correlation identifier of a cancelled cover search.
    public struct CustomResponse: Decodable, Sendable {
        /// The unique request ID for this search.
        public let requestId: String
    }
}
