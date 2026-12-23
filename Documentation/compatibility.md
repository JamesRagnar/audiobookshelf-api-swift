# Compatibility

Supported stable releases are `2.26.0` through `2.39.x`, plus `3.0.0` and `3.0.1`.

The evaluator also recognizes the audited `3.0.0-beta` label at [server commit fefdf5c2e77c](https://github.com/advplyr/audiobookshelf/tree/fefdf5c2e77c62c3b530e51d1dbe7e5db2a8418f). Beta builds can reuse the same version string, so the audit evidence applies to that source revision.

`ServerCompatibility` evaluates the overall range. It does not gate individual members, so check the server version before using anything listed below.

Overall range support does not guarantee identical behavior for every operation across server patch releases. In particular, callers should check the full server patch version before offering legacy settings writes or library-scoped narrator mutations.

## Runtime Evaluation

Use `ServerCompatibility` with the server version returned by `CheckServerStatus`. The evaluator accepts unsigned, unpadded `MAJOR.MINOR.PATCH` stable releases and the explicitly audited `3.0.0-beta` label. Other prerelease and build suffixes return `.unknownVersionFormat`. Stable versions 3.0.2 and later return `.aboveTestedRange`. Check operation-specific version requirements separately.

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

## Authentication Response Absence

Login and refresh return a nullable `userDefaultLibraryId` throughout the maintained range when no library is accessible. Their Swift `userDefaultLibraryID` properties are optional. Handle absence before selecting a library.

Refresh-token rotation and retry grace differ by version. Previous-token grace starts at 2.35.0 with a one-minute window. From 2.36.0 the window is configurable, defaulting to ten minutes. Keep token values opaque and let the server determine validity; logout's current/previous-token matching is not the refresh endpoint's grace policy.

## 3.0.0 and 3.0.1

The v3 support declaration is based on source inspection and client contract tests. Live server verification is pending. [v3.0.0 source](https://github.com/advplyr/audiobookshelf/tree/b92e7516cdc9c865a2ba6d8b19b3042155ae3fda) · [v3.0.1 source](https://github.com/advplyr/audiobookshelf/tree/a77c777f792148efb6cca180c3dae3c80e61677b)

- REST and socket authentication reject legacy non-expiring user tokens. Use the access/refresh flow for user login or a supported API key for integrations. The user response omits `token` and `isOldToken`. Login and refresh still return the requested tokens. The OpenID app callback returns `accessToken` and drops the legacy `setToken` parameter.
- Local playback sync returns 403 when the caller cannot access the item. Batch sync returns HTTP 200 with a per-entry `statusCode: 403`. Use each result to determine whether the corresponding history entry was accepted.
- Raw item covers with unsupported extensions return 400 (`GetLibraryItemCover.AudiobookshelfError.badRequest`). Deleting a root user's API key as a non-root user returns 403 (`DeleteAPIKey.AudiobookshelfError.forbidden`).
- Task listings and socket events are filtered by user access. Non-admin task responses omit `queuedTaskData` even when requested. Author, series, item removal, and library removal events go to users with library access. Podcast episode download events are filtered by item access, and stream resets go to the session owner.
- Starting in 3.0.1, batch item scan and quick match return 403 if any matched item is inaccessible. Their existing `forbidden` mappings cover this response.
- Both stable releases include all four 2.39 podcast episode batch routes and accept chapter starts at zero. The source-pinned beta differs on both points.

## 2.39.0

Source-review baseline: [v2.39.0, commit 59fedc7ebd3f](https://github.com/advplyr/audiobookshelf/tree/59fedc7ebd3f1b623a335ec14736de6f6d8c0331), used for the 2.39.0 behavior notes below.

- Podcast episode batch get, update, delete and download routes are new on 2.39.0. Check the server version before using their interfaces. Missing matches are skipped, while a matched inaccessible podcast rejects the whole request. These endpoints do not return per-entry receipts; see each interface's documentation.
- `UploadFile.Request(overwrite:)` controls replacement on 2.39.0; nil omits the multipart field, and older servers ignore it. Existing item folders can receive new files. Conflicts map to `conflict` (409); the networking error retains JSON conflict details. `CheckPathExists` maps filesystem lookup failures to `internalError` (500).
- Podcast episode chapters may omit IDs and end positions throughout the supported range. Book chapters require both. See [chapter types](migration.md#podcast-chapters) for Swift representation details.
- `UpdatePodcastEpisode` and the new batch update accept chapter starts at zero on 2.39.0. Earlier stable releases and the pinned v3 source reject zero starts. Enclosure lengths are normalized to nonnegative integer bytes or null; invalid nonfinite chapter starts and publication times are rejected or ignored by the server.
- `SyncLocalSession` maps 403 to `forbidden` when a non-admin attempts to update another user's stored session. `SyncLocalSessionsBatch` still returns 200 with per-entry failures; `SyncResult.statusCode` preserves the new optional 403 value.
- `UpdateUserEReaderDevices` maps 403 to `forbidden` when `createEreader` is denied.
- Legacy `/api/series/:id` routes return 404 when the series library is inaccessible or no books are visible. Library-scoped series routes retain library-access 403 and return 404 when the requested series has no visible books. Playlist creation and batch add reject mismatched library/episode references with their existing 400 mapping. Unlinking the root user's OpenID as a non-root admin uses the existing 403 mapping.
- Collection listings filter books in partially visible collections. The collection model and mutation nullability remain unchanged. Duplicate collection additions use existing 400 handling.
- Author descriptions are sanitized both on write and serialization, and may become null. Existing optional fields cover this. Raw author-image and library-cover IDs require UUIDs too; invalid IDs use existing 400 mappings.
- Local progress updates allowlist stored progress fields. `progress` still has legacy handling, `lastUpdate` still has its timestamp path, and `createdAt` remains a creation-only input. Request identity fields do not retarget an existing record. See [media progress](media-progress.md).
- Login failures share a process-wide rate limit; password-change failures are limited per user. Refresh and OpenID routes no longer use that limiter. Unmapped 429 responses retain status, body and headers through networking.
- Invalid `search_covers` socket payloads produce the existing error shape, possibly without `requestId`. Valid command/result schemas are unchanged. RSS slugs containing a null byte are rejected with 400; XML RSS delivery remains outside the package surface.

## 2.38.0

- `PatchMediaProgress` returns 403 (`forbidden`) for inaccessible books or podcast episodes, and 400 for an episode paired with a different library-item ID. Batch writes skip rejected entries and return 200 for a nonempty batch, even if all entries are rejected, with no per-entry receipts. An absent or empty batch returns 400. These new item-access checks apply to writes; progress GET and DELETE did not gain them.
- `CreateCollection`, `UpdateCollection`, `CollectionAddBook`, `CollectionRemoveBook`, `CollectionBatchAddBooks`, and `CollectionBatchRemoveBooks` return `Collection?`. On 2.38.0+, mutation results are filtered for the requesting user's tag and explicit-content permissions. JSON `null` means successful completion with no visible representation of a nonempty collection. A partially visible collection contains only visible books; an actually empty collection remains an object with `books: []`.
- Removing a collection book requires update permission. Whole-collection deletion still requires delete permission.
- Deleting another user's persisted playback session requires admin/root access in addition to the endpoint's existing permission rules.
- `GetLibraryItemsInProgress` excludes inaccessible items.
- With access to all libraries disabled, an empty library allow list returns no libraries. With access to all tags disabled, an empty tag allow list denies all items; an empty tag block list denies none.
- Authorized multipart request shapes remain unchanged. Scanner deduplication, iTunes author cleanup, and sanitization of podcast description/subtitle read from audio tags require no new package fields or request encoding.

See [socket audiences](sockets.md#2380-event-audiences) for event delivery and [migration](migration.md#collection-mutation-results) for nullable-result handling.

## 2.37.2

Source-review baseline: Audiobookshelf `v2.37.2`, commit `edb1f7efc92ecacdef51aafb4d9d5054ce10604f`. The RSS image URL and empty external-book search response fixtures are source-derived. The search test verifies package response handling, not execution of the upstream provider fix.

`RSSFeedMetadata.imageUrl` can contain a relative cover path with a cache-busting query, such as `/feed/feed-slug/cover.jpg?ts=1792786680000`. Preserve the complete string. This applies to library-item, collection, and series feeds. Covers without a timestamp have no query suffix; the missing-cover fallback remains `/Logo.png`.

Audible searches with missing/null upstream products now return an empty result array instead of failing inside the provider. `SearchExternalBooks.Response` remains nonoptional.

The server accepts repeated multipart file fields. `UploadFile.Request` supplies one file per request.

`ROUTER_BASE_PATH` is normalized to an empty root prefix or a prefix with a leading slash and no trailing slash. Existing REST and socket construction already preserves a configured URL prefix; no request-construction change is required.

## 2.37.0 and 2.37.1

API-key JWT socket authentication and Audible external-book explicit flags start at 2.37.0. Access tokens remain supported; refresh tokens are not socket credentials. External-book explicit is optional, with missing/null meaning unknown.

Local cover PATCH still selects an image path. On 2.37.0+ its normalized path must match metadata.path of a scanned file belonging to the item. URL download uses POST with url; image bytes use a multipart POST part named cover.

Resized/cached artwork identifiers must be UUIDs. Invalid/nonpositive requested dimensions become unspecified; positive values clamp to 4096. The cache defaults missing width to 400, uses proportional height when omitted, and requires positive safe integer dimensions with webp/jpeg/png. Raw requests bypass resized-cache handling. Existing query serialization is unchanged. Library-cover accelerated delivery retains its 204 response mapping.

## 2.36.1

The server silently ignores these seven legacy `/api/settings` properties while returning HTTP 200: `metadataFileFormat`, `rateLimitLoginRequests`, `rateLimitLoginWindow`, `backupPath`, `loggerDailyLogsToKeep`, `loggerScannerLogsToKeep`, and `podcastEpisodeSchedule`. A nil property is omitted by the client. A non-nil legacy property is still encoded and sent. Deprecation does not suppress transmission, and HTTP 200 does not prove that a supplied setting changed.

The typed media payload omits `ebookFile`, `chapters`, and `audioFiles`; those remain response fields. This client-side omission is separate from the server ignoring those fields if another client sends them. Chapter writes use `UpdateLibraryItemChapters`.

Resized artwork accepts `webp`, `jpeg`, and `png`. Auth custom messages are sanitized by the server, so the returned value may differ from submitted HTML. Missing-share requests require the session cookie obtained through `GetMediaShare`. Narrator mutations are library-isolated on v2.36.1; older supported servers may affect matching narrators in other libraries.

## 2.36.0

The following members require 2.36.0 or have the older-server behavior listed below.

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

Other behavior from 2.36.0:

- `UpdatePassword` destroys the user's other authentication sessions. A matching refresh cookie or `refreshToken` header keeps one session alive; the cookie takes precedence. The header also requests rotated tokens in the JSON response. Without it, a cookie-only rotation returns status text and `Response.user` is nil. If neither credential matches a session, all sessions are invalidated.
- Refresh tokens no longer authenticate REST or socket requests. Use access tokens.
- The refresh token grace period defaults to 10 minutes, up from 1, and is configurable. Retrying a refresh with a superseded token returns the current refresh token and issues a fresh access token instead of failing.
- Expanded library item JSON is now a superset of minified. `LibraryItem.numFiles`, `Book.numTracks`, `Book.numAudioFiles`, `Book.numChapters`, `Book.ebookFormat`, `Podcast.numEpisodes` and `Podcast.size` are populated on expanded responses and `item_updated` payloads, where they were previously null.
- `UpdatePodcastEpisode` can set an enclosure with no type or length, so `PodcastEpisodeEnclosure.type` and `PodcastEpisodeEnclosure.length` are easier to encounter as null.
- `DownloadMultipleLibraryItems` returns 403 when the user lacks access to any requested item.
- `DeleteUser` returns 403 rather than 400 when the target is the root user.

## 2.33.2

Share playback sessions first include optional coverAspectRatio: 0 rectangular, 1 square. Ordinary sessions omit it; older and null values decode as nil.

## 2.32.0

External-book tags change from comma-separated strings to string arrays. Both representations remain supported; unrelated types fail decoding. Provider publishedYear remains normalized from either a string or integer.

## 2.31.0

| Member | Older servers |
| --- | --- |
| `GetSearchProviders` | Endpoint does not exist |

## 2.30.0

Streaming cover-search commands and events become available, including SearchCoversEvent, CancelCoverSearchEvent, CoverSearchResult, CoverSearchComplete and CoverSearchError. Their payload shapes are unchanged.

For earlier Swift source changes, see the [migration guide](migration.md).
