# Requests

`AudiobookshelfAPI` defines typed REST interfaces. Request execution is handled by `RagnarNetworking`.

## Basic Request Flow

Configure the server URL, including any Audiobookshelf base path, and supply your application's credential lifecycle:

```swift
import AudiobookshelfAPI
import RagnarNetworking

let client = APIClient(
    configuration: ServerConfiguration(url: serverURL),
    credentialSource: .refreshing(
        read: { try await authStore.readAccessToken() },
        refresh: { try await authStore.refresh() }
    )
)

let status = try await client.send(CheckServerStatus.self, .init())
let item = try await client.send(GetLibraryItem.self, .init(itemID: "item-id"))
```

`authStore` is an application-owned example. Its refresh operation must finish after the access token read by `readAccessToken()` reflects the completed refresh. For credentials without refresh, use `.readOnly { accessToken }`. A client initialized with only `configuration:` can send requests that declare no authentication scheme.

## Authentication Model

- Interfaces that do not require bearer authentication declare `authentication: nil` and do not read the client's credential source.
- Authenticated interfaces declare bearer authentication. The default configuration applies `Authorization: Bearer <credential>`.
- With a refreshing source, the client coalesces refreshes and retries a challenged request once, reading the current credential again. The default challenge policy treats an unmodelled 401 as a challenge; an exact 401 mapping in an interface suppresses that behavior.

Login and refresh declare their own 401 errors and do not trigger another automatic refresh. Refresh and logout supply `x-refresh-token` explicitly, with no bearer authentication. Login sends `x-return-tokens: true` when `returnRefreshToken` is true; false selects cookie-based delivery of the refresh token. An empty password remains valid input for passwordless root accounts.

Refresh prefers a nonempty `x-refresh-token` header over a refresh cookie. Logout prefers the refresh cookie over the header. A transport with cookie storage can therefore log out a different stored session from the header's session. A successful logout response does not prove a token matched a stored session. Logout's `allDevices` option requires server 2.36.0+.

Login and refresh can return `userDefaultLibraryId: null` when no library is accessible. Both response types expose `userDefaultLibraryID` as `String?`; callers must handle absence before using a library ID. Token storage and the UI for an account without libraries belong to the application.

Rate limits and other unmapped failures surface as `ResponseError` with status, response body and response metadata. Login can return 429 throughout the maintained range. Refresh can return 429 on maintained stable releases through 2.38.0; 2.39.0 removes the refresh and OpenID limiters, makes failed local logins share one process-wide bucket, and limits failed password changes per authenticated user. Do not infer that refresh or logout succeeded from a locally cleared credential alone.

Typical startup flow:

1. Call `CheckServerStatus` and inspect `isInit`.
2. Evaluate the server version with `ServerCompatibility` and check the documented prerelease pin when applicable.
3. Authenticate with `Login` or `RefreshToken`.
4. Execute authenticated interfaces through `APIClient`.

## Interface Pattern

Each endpoint wrapper defines the request method, path, query items, headers, body, authentication requirement and response type. Its static `responses: ResponseContract<Response>` declares success statuses and expected endpoint errors. Shared authentication failures normally remain available to the client's challenge policy.

Unknown or unmapped outcomes surface through `RagnarNetworking` error handling. Inspect the response status and body when the interface does not define a typed error; avoid treating server diagnostic text as a stable identifier.

## Response Bodies

The response type determines how a successful body is consumed. `Data` preserves raw file bytes, and `String` reads raw UTF-8, as used by the healthcheck's `OK` response. `Decodable` response types consume JSON. JSON null can decode as an optional response; an empty byte sequence is not JSON null.

`EmptyResponse` deliberately ignores response bytes, including a server's status-text body. Status selection uses matchers such as `.exact(200)` and `.exact(204)`; there is no separate `.noContent` matcher.

## Practical Guidance

- Keep `APIClient` ownership and credential storage in your application layer.
- Use interface types directly instead of constructing endpoint strings in application code.
- Use the configured base URL path for server subpath deployments.
- Check individual version requirements in the [compatibility guide](compatibility.md). `ServerCompatibility` evaluates the overall stable range and explicitly audited prereleases; it does not gate individual members.
