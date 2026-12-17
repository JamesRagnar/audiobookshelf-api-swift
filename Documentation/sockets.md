# Sockets

`AudiobookshelfAPI` provides typed Audiobookshelf event contracts and `ABSSocketSession` for authenticated realtime
updates. `RagnarSocketIO` provides the Socket.IO client, WebSocket transport, heartbeat, and automatic reconnect behavior.

## Create a Session

```swift
import AudiobookshelfAPI
import RagnarSocketIO

let socketClient = SocketIOClient()
let socketSession = ABSSocketSession(client: socketClient)

try await socketSession.connect(
    to: serverURL,
    token: accessToken
)
```

Pass the configured HTTP or HTTPS Audiobookshelf server URL to `connect(to:token:)`. The URL may include a
RouterBasePath, such as `https://example.com/audiobookshelf`. `RagnarSocketIO` resolves the WebSocket scheme,
Socket.IO path, and Engine.IO query items. Do not construct a WebSocket URL or add the access token to the upgrade
request.

Socket authentication accepts an opaque bearer credential. Access tokens work throughout the
maintained range; API-key JWTs require server 2.37.0+. Refresh tokens are unsupported credentials.
API keys must be active, unexpired and owned by an active user; these are server outcomes.
The session transmits the credential unchanged after initial connection and automatic reconnect.
The same init and auth_failed shapes are used for both credentials. Failure messages such as
"Invalid API key" and "API key expired" are diagnostic text, not stable control-flow identifiers.

Use `updateToken(_:)` when the bearer credential changes. If the transport is connected, the session retries authentication
without replacing it. Only one authentication attempt is outstanding at a time. Updates received during that attempt are coalesced to the newest token, and a superseded reply cannot publish authenticated readiness. Returning from `updateToken` acknowledges scheduling, not server authentication.

```swift
try await socketSession.updateToken(newAccessToken)
```

## Transport and Authentication State

Transport state and Audiobookshelf authentication state are separate.

```swift
for await status in await socketSession.statusUpdates() {
    switch status {
    case .connected:
        print("Socket.IO connected")
    case .reconnecting(let attempt):
        print("Reconnect attempt \(attempt)")
    default:
        break
    }
}
```

`connect` starts the connection process; returning from it does not establish transport or Audiobookshelf authentication readiness. A connected transport is not ready for Audiobookshelf events until the server responds to authentication with `init`. Public `emit` checks transport readiness through the client, so callers must wait for application authentication before sending protected commands.

```swift
var lastConnectionID: UInt64?
var lastUserID: String?

for await state in await socketSession.authStateUpdates() {
    switch state {
    case .authenticated(let connectionID, let userID, let username):
        if connectionID != lastConnectionID || userID != lastUserID {
            lastConnectionID = connectionID
            lastUserID = userID
            await reloadRelevantRESTSnapshots()
            print("Authenticated as \(userID) / \(username)")
        }

    case .failed(let message):
        print("Socket authentication failed: \(message)")

    case .unauthenticated, .authenticating:
        break
    }
}
```

`authStateUpdates()` is a current-state stream. It emits the current value immediately and buffers only the newest
state. It is not a lossless event log. Each successfully authenticated Socket.IO connection receives a new monotonically
changing `connectionID`, including the initial connection and every successful reconnect. Successful credential renewal for the same account preserves that ID. Use a fresh client and session before switching accounts or server URLs. The session is bound to its first server URL, including before authentication completes. A detected identity change disconnects the transport, publishes failure and makes future connection or token updates throw `ABSSocketSession.LifecycleError.requiresNewSession`. Detection follows the server reply, so it is not a substitute for replacing the session before an intentional account switch.

Run the relevant REST snapshot load after every new authenticated `connectionID`. The `init` payload identifies the
authenticated user but is not a complete application snapshot.

## Receive Server Events

Server-originated event types conform to `SocketEvent`. Their streams are throwing so invalidation and explicitly
loss-sensitive delivery failures can reach the consumer.

```swift
let itemEvents = await socketSession.events(for: ItemUpdatedEvent.self)

do {
    for try await item in itemEvents {
        apply(item)
    }
} catch {
    await reloadAffectedRESTSnapshot()
    let replacement = await socketSession.events(for: ItemUpdatedEvent.self)
    consume(replacement)
}
```

Event contracts use `.bounded` delivery by default. The stream retains the oldest 64 pending values and discards an
occurrence when the buffer is full or its payload does not satisfy the event schema. The subscription remains active.
Replaceable snapshots and explicitly droppable telemetry may declare `.latest` instead.

Override the contract only when the consumer has a deliberate delivery requirement:

```swift
let logs = await socketSession.events(
    for: LogEvent.self,
    policy: try .latest(capacity: 10)
)
```

`.latest` applies to an entire subscription, not to individual entity keys. Do not apply it to mixed item, task, track,
stream, or user progress events. Use `.lossless` when the consumer must detect any gap. A lossless stream terminates
with `SocketIOError.bufferOverflow` or `SocketIOError.eventDecodingFailed`.

After overflow or decoding termination, treat the affected feature state as potentially desynchronized. Reload its REST
snapshot before opening a replacement event stream because the server provides no replay or missed-event signal.

`ABSSocketSession` subscribes to the `init` and `auth_failed` authentication events with `.lossless` delivery. A malformed
payload or authentication buffer overflow terminates only the affected subscription. The session reports the failure, disconnects the transport whose authentication state is now uncertain,
and installs a replacement observer. Reconnection creates fresh authentication subscriptions, discarding
old authentication replies while preserving application event subscriptions. This prevents an
authentication attempt from remaining indefinitely `.authenticating` after an undetected gap. Replacing an observer does not itself reconnect or resend authentication. An asynchronous authentication-send failure likewise disconnects the uncertain transport and retains the newest desired credential for a subsequent connection.

Transcode lifecycle events are an exception to REST snapshot recovery. `GetOpenSession` confirms that a playback session
exists, but the server response does not include the live transcode stream, reset state, completion state, or failure.
The server provides no other REST endpoint for that state. If `stream_reset` or `stream_error` may have been missed, do
not infer transcode health from the playback session. Recover playback by establishing a new authoritative stream.

## 2.38.0 Event Audiences

On server 2.38.0+, `collection_added`, `collection_updated`, and `collection_removed` go only to
connected sockets belonging to the user performing the mutation. Collections remain shared entities;
other users must refresh their REST state to observe those changes. Collection event payloads are
filtered for that user's permissions. No collection event is emitted when the filtered representation
is null.

`rss_feed_open` and `rss_feed_closed` are delivered only to users with library access. A close event
may be omitted when the entity's library cannot be resolved. `notifications_updated` reports updated
notification settings and goes only to admin/root users.

Event names and non-null payload schemas remain unchanged. Collection event schemas remain
nonoptional; audience filtering is performed by the server.

## Emit Client Events

Client-originated event types conform to `EmittableSocketEvent`. `ABSSocketSession.emit` accepts those types except the reserved `auth` event. Use `connect` or `updateToken` for authentication; manual auth emission throws `LifecycleError.authenticationManagedBySession`. A bare SocketClient can use AuthEvent when implementing its own service lifecycle.

```swift
try await socketSession.emit(SetLogListenerEvent.self, 2)
try await socketSession.emit(PingEvent.self)
```

Transport reconnect restores Socket.IO event subscriptions, but it does not restore application-level server listeners.
Re-emit commands such as `set_log_listener` after every new authenticated `connectionID` when the feature still needs
them.

## Disconnect and Invalidate

```swift
await socketSession.disconnect()
```

`disconnect()` closes the active transport, clears the server and bearer credential, resets authentication state, and
preserves application event subscriptions and their pending buffered values for later reuse with the same account. Reconnect also preserves pending values; neither operation provides replay or clears already queued events.

```swift
await socketSession.invalidate()
```

`invalidate()` publishes `.unauthenticated`, permanently finishes session-owned state observation, and delegates permanent
invalidation to the client. The client finishes event streams with `SocketIOError.invalidated`. Create a new client and
session after invalidation.

Streaming cover-search results carry `covers: [String]` and `total` per provider; the legacy first-cover convenience is optional. Request validation errors can omit `requestId`, and an outer manager failure can omit a provider error message. Use unpredictable globally unique search IDs because the server manager shares its ID namespace across sockets.

Streaming cover-search commands and events require server 2.30.0+: SearchCoversEvent,
CancelCoverSearchEvent, CoverSearchResult, CoverSearchComplete, CoverSearchError and related events.
