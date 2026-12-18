import Foundation
import RagnarNetworking

/// This endpoint retrieves a library item.
public struct GetLibraryItem: Interface {
    // MARK: - Request

    /// Parameters for `GET /api/items/{itemID}`.
    public struct Request: InterfaceRequest {
        /// Optional response enrichments requested through the `include` query parameter.
        public enum IncludeOption: String {
            case progress

            /// Admin/book share context on 2.26.0+; detail requires expanded=true.
            /// Inclusion is not guaranteed on every entity/shelf variant.
            case share

            case rssfeed

            /// Transmitted for compatibility; this detail endpoint ignores authors.
            case authors

            case downloads
        }

        public let method: RequestMethod = .get

        public let path: String

        public let queryItems: [URLQueryItem]?

        public let headers: [String: String]? = nil

        public let body: Body = .init()

        public let authentication: AuthenticationScheme? = .bearer

        /// Creates a request to retrieve library item.
        ///
        /// - Parameters:
        ///   - itemID: The ID of the library item to retrieve.
        ///   - expanded: Whether to return Library Item Expanded instead.
        ///   - include: Additional data; requires expanded=true.
        ///   - episode: If requesting `progress` for a podcast, the episode ID to get progress for.
        public init(
            itemID: String,
            expanded: Bool? = nil,
            include: Set<IncludeOption>? = nil,
            episode: String? = nil
        ) {
            self.path = "/api/items/\(itemID)"

            var queryItems: [URLQueryItem] = []
            queryItems.appendIfPresent("expanded", expanded?.binaryString)
            queryItems.appendIfPresent("include", include?.joined())
            queryItems.appendIfPresent("episode", episode)
            self.queryItems = queryItems
        }
    }

    // MARK: - Response

    /// The result returned by ``GetLibraryItem``.
    public typealias Response = LibraryItem

    // MARK: - Errors

    /// Endpoint failures reported by ``GetLibraryItem``.
    public enum AudiobookshelfError: Error, Sendable {
        /// You do not have access to this library item (HTTP 403).
        case forbidden

        /// No library item exists with the given ID (HTTP 404).
        case notFound
    }

    // MARK: - Response Contract

    public static let responses = ResponseContract<Response>(
        success: .exact(200),
        failures: [
            .code(403, .error(AudiobookshelfError.forbidden)),
            .code(404, .error(AudiobookshelfError.notFound))
        ]
    )
}
