# Swift API Migration

This guide records earlier contract corrections; the presentation cleanup does not rename public symbols or change payload shapes. See [compatibility](compatibility.md) for server-version requirements.

Existing initializers are retained where they can express a valid request. These source changes preserve actual server states rather than inventing IDs, names or empty collections:

| Surface | Caller migration |
| --- | --- |
| Login/RefreshToken `userDefaultLibraryID`; Backup `key`/`serverVersion`; Author `name`; ExternalBookSearchResult `title`; RSSFeedMetadata `title` | Handle nil for valid absent server values. |
| DeviceInfo `id`, `deviceId`, `clientName`; Device `userId`, `ipAddress`, `deviceName`, `clientName` | Handle missing historical or nullable device data. Numeric historical SDK versions normalize to strings. |
| RSSFeedEpisode `explicit` | Use `Bool?` directly instead of parsing a text flag. Enclosure `size` is exposed separately from parsed-feed `length`. |
| ServerSettings/UpdateServerSettings `maxBackupSize` | Use `Double` for fractional gigabytes; convert existing Int variables explicitly. |
| SearchCovers | Initialize with title/author/provider/podcast parameters; consume optional URL-string results. The old query/ASIN shape did not match the route. |
| SearchChapters | Initialize with ASIN/region; response is `JSONValue` preserving provider JSON and the server's HTTP-200 error object. It is not library chapter search. |
| SearchExternalPodcasts | Handle a nil result for a null search response. |
| SearchPodcastEpisode | Each match wraps its feed episode as `match.episode`. |
| CoverSearchResult | Consume `covers` and `total`; the first-cover convenience is optional. Error request IDs/provider messages can be absent. |
| GetLibraryStats | Handle absent podcast author aggregates, nullable author names and item titles/durations, and Double durations. |
| RemoveLibraryMetadataFiles `removed` | Handle absence when the server reports no matching metadata files. |
| GetLibrarySeries pagination | Pass an explicit limit/page when a bounded page is wanted; omitted values now use server defaults. |
| GetNotificationData.NotificationEvent `testData` | Read `JSONValue` entries, including numeric examples. |
| GetUserListeningStats `items` | Consume `ListenedItem` aggregate objects instead of scalar numbers. |
| PurgeCacheAll | Compatibility alias for PurgeCache; its 403 handling now matches the canonical interface. Formerly distinct request-type overloads may need consolidation. |
| GetAllSessions 401 | Refreshing clients now replay ordinary bearer challenges. A terminal 401 is a generic response error; the old enum member is retained. |
| PlaylistBatchAddItems body | The body is an object with `items`, matching the server; ordinary initializer call sites are preserved. |
| ABSSocketSession | Credential changes are serialized. Replace the client/session before changing accounts or an authenticated server context. Account mismatch is a lifecycle failure. |

Typed endpoint error enums gained cases for verified validation/access failures. Exhaustive switches may require corresponding cases. Generic rate-limit and server failures continue preserving their status, bytes and headers through RagnarNetworking.

Use explicit partial-write payloads, such as `UpdateAuthor.Request(authorId:update:)`, `UpdateCollection.Request(collectionID:update:)`, and `UpdateEmailSettings.Request(update:)`, when omission must differ from JSON null. The earlier convenience initializers continue omitting nil fields.

## Podcast Chapters

`PodcastEpisode.chapters` and episode updates use `PodcastChapter`, whose `id` and `end` are optional and positions use `Double`. Convert explicitly typed `[BookChapter]` episode writes to `[PodcastChapter]` and handle absent identifiers/end positions when reading. Book chapters retain required fields. `PlaybackSession.chapters` uses `PlaybackChapters`; switch over `.book` and `.podcast` to access the media-specific array.

## Collection Mutation Results

Collection creation, update and book mutations return `Collection?`. Handle nil as successful completion without a visible collection representation, rather than an error or an empty collection.

## Naming Compatibility

Existing `Id`/`Url` property spellings, `GetSeriesById`, `GetLibrarySeriesById`, `RssFeedOpenEvent`, `RssFeedClosedEvent` and socket payload names such as `Body` and `CustomResponse` remain available. The source conventions prefer `ID`, `URL`, `RSS` and `Payload` for new APIs; they do not require callers to migrate existing names.
