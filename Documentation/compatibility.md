# Compatibility

Supported stable server range: `>= 2.26.0` and `<= 2.39.x`.

Audited prerelease: `3.0.0-beta` at [server commit fefdf5c2e77c](https://github.com/advplyr/audiobookshelf/tree/fefdf5c2e77c62c3b530e51d1dbe7e5db2a8418f). The evaluator recognizes this label. Beta builds can reuse the same version string; this source audit does not establish behavior for every deployment reporting that label. Later prereleases and stable 3.0.0 are outside this declaration. Validation comprised source tracing, client contract tests and Apple-platform builds, with no live v3 server integration run.

`ServerCompatibility` evaluates the overall range. It does not gate individual members, so check the
server version before using anything listed below.

Overall range support does not guarantee identical behavior for every operation across server patch
releases. In particular, callers should check the full server patch version before offering legacy
settings writes or library-scoped narrator mutations.

## 2.39.0

Source-review baseline: [v2.39.0, commit 59fedc7ebd3f](https://github.com/advplyr/audiobookshelf/tree/59fedc7ebd3f1b623a335ec14736de6f6d8c0331), compared with v2.38.0. The minimum remains 2.26.0; the pinned v3 prerelease was not broadened.

- Podcast episode batch get, update, delete and download routes are new on 2.39.0. Check the server version before using their interfaces. Missing matches are skipped, while a matched inaccessible podcast rejects the whole request. These endpoints do not return per-entry receipts; see each interface's documentation.
- `UploadFile.Request(overwrite:)` controls replacement on 2.39.0; nil omits the multipart field, and older servers ignore it. Existing item folders can receive new files. Conflicts map to `conflict` (409); the networking error retains JSON conflict details. `CheckPathExists` maps filesystem lookup failures to `internalError` (500).
- `PodcastEpisode.chapters` and `UpdatePodcastEpisode.Request` now use `PodcastChapter`, whose `id` and `end` are optional and positions use `Double`. The server accepts title/start-only chapters and returns them unchanged, including on older supported versions. Callers with explicitly typed `[BookChapter]` episode updates must construct `[PodcastChapter]`; readers must unwrap optional id/end. Book chapters retain their required fields. `PlaybackSession.chapters` now uses `PlaybackChapters`: switch over `.book` or `.podcast` to access each media-specific array. Book playback chapters still require id/end; podcast playback accepts their absence.
- `UpdatePodcastEpisode` and the new batch update accept chapter starts at zero on 2.39.0. Earlier stable releases and the pinned v3 source reject zero starts. Enclosure lengths are normalized to nonnegative integer bytes or null; invalid nonfinite chapter starts and publication times are rejected or ignored by the server.
- `SyncLocalSession` maps 403 to `forbidden` when a non-admin attempts to update another user's stored session. `SyncLocalSessionsBatch` still returns 200 with per-entry failures; `SyncResult.statusCode` preserves the new optional 403 value.
- `UpdateUserEReaderDevices` maps 403 to `forbidden` when `createEreader` is denied.
- Legacy `/api/series/:id` routes return 404 when the series library is inaccessible or no books are visible. Library-scoped series routes retain library-access 403 and return 404 when the requested series has no visible books. Playlist creation and batch add reject mismatched library/episode references with their existing 400 mapping. Unlinking the root user's OpenID as a non-root admin uses the existing 403 mapping.
- Collection listings now correctly filter books in partially visible collections. The collection model and mutation nullability remain unchanged. Duplicate collection additions use existing 400 handling.
- Author descriptions are sanitized both on write and serialization, and may become null. Existing optional fields cover this. Raw author-image and library-cover IDs now require UUIDs too; invalid IDs use existing 400 mappings.
- Local progress updates now allowlist stored progress fields. `progress` still has legacy handling, `lastUpdate` still has its timestamp path, and `createdAt` remains a creation-only input. Request identity fields do not retarget an existing record. See [media progress](media-progress.md).
- Login failures share a process-wide rate limit; password-change failures are limited per user. Refresh and OpenID routes no longer use that limiter. Unmapped 429 responses retain status, body and headers through networking.
- Invalid `search_covers` socket payloads now produce the existing error shape, possibly without `requestId`. Valid command/result schemas are unchanged. RSS slugs containing a null byte are rejected with 400; XML RSS delivery remains outside the package surface.

## 2.38.0

Added Audiobookshelf 2.38 compatibility, typed progress-write access denial, and nullable permission-filtered collection mutation responses. Updated socket audience and permission guidance. Maintained server range is 2.26.0 through 2.38.x.

- `PatchMediaProgress` returns 403 (`forbidden`) for inaccessible books or podcast episodes, and
  400 for an episode paired with a different library-item ID. Batch writes skip rejected entries
  and return 200 for a nonempty batch, even if all entries are rejected, with no per-entry receipts.
  An absent or empty batch returns 400. These new item-access checks apply to writes; progress
  GET and DELETE did not gain them.
- `CreateCollection`, `UpdateCollection`, `CollectionAddBook`, `CollectionRemoveBook`,
  `CollectionBatchAddBooks`, and `CollectionBatchRemoveBooks` now return `Collection?`.
  On 2.38.0+, mutation results are filtered for the requesting user's tag and explicit-content
  permissions. JSON `null` means successful completion with no visible representation of a
  nonempty collection. A partially visible collection contains only visible books; an actually
  empty collection remains an object with `books: []`.
- Removing a collection book requires update permission. Whole-collection deletion still
  requires delete permission.
- Deleting another user's persisted playback session requires admin/root access in addition to
  the endpoint's existing permission rules.
- `GetLibraryItemsInProgress` excludes inaccessible items.
- With access to all libraries disabled, an empty library allow list returns no libraries.
  With access to all tags disabled, an empty tag allow list denies all items; an empty tag block
  list denies none.
- Authorized multipart request shapes remain unchanged. Scanner deduplication, iTunes author
  cleanup, and sanitization of podcast description/subtitle read from audio tags require no new
  package fields or request encoding.

The six optional collection mutation responses are **breaking public API changes**. Unwrap a
returned collection before use and handle nil as successful completion without a visible collection
representation. See [socket audiences](sockets.md#2380-event-audiences) for the corresponding
event behavior.

The maintained minimum remains 2.26.0. The compatibility helper evaluates the minor-line range;
it does not establish that every future patch was audited.

## 2.37.2

Source-review baseline: Audiobookshelf `v2.37.2`, commit
`edb1f7efc92ecacdef51aafb4d9d5054ce10604f`. The new RSS image URL and empty external-book
search response fixtures are source-derived. The search test verifies package response handling,
not execution of the upstream provider fix.

`RSSFeedMetadata.imageUrl` can contain a relative cover path with a cache-busting query, such as
`/feed/feed-slug/cover.jpg?ts=1792786680000`. Preserve the complete string. This applies to
library-item, collection, and series feeds. Covers without a timestamp have no query suffix;
the missing-cover fallback remains `/Logo.png`.

Audible searches with missing/null upstream products now return an empty result array instead
of failing inside the provider. `SearchExternalBooks.Response` remains nonoptional.

The server now accepts repeated multipart file fields. The existing structured single-file
`UploadFile.Request` remains valid. No multi-file initializer is added.

`ROUTER_BASE_PATH` is normalized to an empty root prefix or a prefix with a leading slash and no
trailing slash. Existing REST and socket construction already preserves a configured URL prefix;
no request-construction change is required.

This patch requires no new endpoint, model field, optionality change, dependency update, or increase
to the minimum maintained server version. The compatibility helper assesses the minor-line range;
it does not establish that every future patch was audited.

## 2.37.0 and 2.37.1

API-key JWT socket authentication and Audible external-book explicit flags start at 2.37.0.
Access tokens remain supported; refresh tokens are not socket credentials.
External-book explicit is optional, with missing/null meaning unknown.

Local cover PATCH still selects an image path. On 2.37.0+ its normalized path must match
metadata.path of a scanned file belonging to the item. URL download uses POST with url;
image bytes use a multipart POST part named cover.

Resized/cached artwork identifiers must be UUIDs. Invalid/nonpositive requested dimensions
become unspecified; positive values clamp to 4096. The cache defaults missing width to 400,
uses proportional height when omitted, and requires positive safe integer dimensions with
webp/jpeg/png. Raw requests bypass resized-cache handling. Existing query serialization is
unchanged. Library-cover accelerated delivery retains its 204 response mapping.

2.37.1 introduces no additional package-exposed response shape changes.

## 2.33.2

Share playback sessions first include optional coverAspectRatio: 0 rectangular, 1 square.
Ordinary sessions omit it; older and null values decode as nil.

## 2.32.0

External-book tags change from comma-separated strings to string arrays. Both representations
remain supported; unrelated types fail decoding. Provider publishedYear remains normalized
from either a string or integer.

## 2.30.0

Streaming cover-search commands and events become available, including SearchCoversEvent,
CancelCoverSearchEvent, CoverSearchResult, CoverSearchComplete and CoverSearchError.
Their payload shapes are unchanged.

## 2.26.0 maintained-range corrections

The corrected REST contracts apply across 2.26.0...2.37.1.
They are not operations newly introduced in 2.37. Nullable ownership, ISO share/API-key dates,
RSS episode normalization, write shapes, logger/task models and separate year statistics are
maintained-range corrections. No transport fallback, OIDC wrapper or auth-flow implementation is added.

## 2.36.1

The server silently ignores these seven legacy `/api/settings` properties while returning HTTP 200:
`metadataFileFormat`, `rateLimitLoginRequests`, `rateLimitLoginWindow`, `backupPath`,
`loggerDailyLogsToKeep`, `loggerScannerLogsToKeep`, and `podcastEpisodeSchedule`. A nil property is
omitted by the client. A non-nil legacy property is still encoded and sent. Deprecation does not
suppress transmission, and HTTP 200 does not prove that a supplied setting changed.

The typed media payload omits `ebookFile`, `chapters`, and `audioFiles`; those remain response fields.
This client-side omission is separate from the server ignoring those fields if another client sends
them. Chapter writes use `UpdateLibraryItemChapters`.

Resized artwork accepts `webp`, `jpeg`, and `png`. Auth custom messages are sanitized by the server,
so the returned value may differ from submitted HTML. Missing-share requests require the session
cookie obtained through `GetMediaShare`. Narrator mutations are library-isolated on v2.36.1; older
supported servers may affect matching narrators in other libraries.

## 2.36.0

Added. On older servers the endpoint does not exist unless noted.

| Member | Older servers |
| --- | --- |
| `GetYourAuthSessions` | Unavailable |
| `DeleteYourAuthSession` | Unavailable |
| `GetAllMediaProgress` | Read `GetYourUser` instead |
| `GetYourBookmarks` | Read `GetYourUser` instead |
| `GetYourBookmarksForLibraryItem` | Unavailable |
| `UpdatePassword(refreshToken:)` | Header ignored; `Response.user` is nil and existing authentication sessions remain valid |
| `Logout(allDevices:)` | Parameter ignored; only the current session is logged out |
| `ServerSettings.timeZone` | Null |
| `UpdatePodcastEpisode` `enclosure` | Field ignored |
| `AuthorsNumBooksUpdatedEvent` | Never emitted |

Changed.

- `UpdatePassword` destroys the user's other authentication sessions. A matching refresh cookie or
  `refreshToken` header keeps one session alive; the cookie takes precedence. The header also requests
  rotated tokens in the JSON response. Without it, a cookie-only rotation returns status text and
  `Response.user` is nil. If neither credential matches a session, all sessions are invalidated.
- Refresh tokens no longer authenticate REST or socket requests. Use access tokens.
- The refresh token grace period defaults to 10 minutes, up from 1, and is configurable. Retrying a refresh with a superseded token
  returns the current refresh token and issues a fresh access token instead of failing.
- Expanded library item JSON is now a superset of minified. `LibraryItem.numFiles`, `Book.numTracks`,
  `Book.numAudioFiles`, `Book.numChapters`, `Book.ebookFormat`, `Podcast.numEpisodes` and
  `Podcast.size` are populated on expanded responses and `item_updated` payloads, where they were
  previously null.
- `UpdatePodcastEpisode` can set an enclosure with no type or length, so
  `PodcastEpisodeEnclosure.type` and `PodcastEpisodeEnclosure.length` are easier to encounter as null.
- `DownloadMultipleLibraryItems` returns 403 when the user lacks access to any requested item.
- `DeleteUser` returns 403 rather than 400 when the target is the root user.

## 2.31.0

| Member | Older servers |
| --- | --- |
| `GetSearchProviders` | Endpoint does not exist |

## Authentication Response Absence

Login and refresh return a nullable `userDefaultLibraryId` throughout the maintained range when no library is accessible. Their Swift `userDefaultLibraryID` properties are optional. Callers that previously required a `String` must handle this case explicitly.

Refresh-token rotation and retry grace differ by version. Previous-token grace starts at 2.35.0 with a one-minute window. From 2.36.0 the window is configurable, defaulting to ten minutes. Keep token values opaque and let the server determine validity; logout's current/previous-token matching is not the refresh endpoint's grace policy.

## Runtime Evaluation

Use `ServerCompatibility` with the server version returned by `CheckServerStatus`. The evaluator accepts unsigned, unpadded `MAJOR.MINOR.PATCH` stable releases. The explicitly audited `3.0.0-beta` label is also supported. Other prerelease and build suffixes return `.unknownVersionFormat`; this result does not establish their incompatibility. The stable range remains 2.26.0...2.39.x. Check operation-specific version requirements separately.

```swift
import AudiobookshelfAPI

switch ServerCompatibility.evaluate(serverVersion: status.serverVersion) {
case .supported:
    break
case .belowMinimum:
    // Older than the minimum supported version
case .aboveTestedRange:
    // Newer than the tested range
case .unknownVersionFormat:
    // Version string could not be parsed
}
```


## Swift API Corrections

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
