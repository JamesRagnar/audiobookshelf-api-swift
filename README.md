# Audiobookshelf API Swift

`AudiobookshelfAPI` is a Swift Package for integrating Apple-platform apps with the `audiobookshelf` server API. It provides typed REST interface definitions, shared payload models, server compatibility helpers, and socket support for realtime updates.

## What This Package Provides

- Typed request/response interfaces for the REST API
- Shared models for REST and socket payloads
- Runtime server compatibility checks
- Socket.IO auth/session wrapper for typed event streams
- Swift 6 package with Apple platform support

## Package Structure

- `Sources/AudiobookshelfAPI/Interfaces/`: typed endpoint wrappers
- `Sources/AudiobookshelfAPI/Models/`: shared response and payload models
- `Sources/AudiobookshelfAPI/Socket/`: realtime socket types and `ABSSocketSession`
- `Sources/AudiobookshelfAPI/Compatibility/`: server compatibility helpers

## Server Compatibility

Supported stable range: Audiobookshelf **2.26.0 through 2.39.x**. The source-pinned `3.0.0-beta`
prerelease is also recognized. Individual operations can require a newer server than the minimum.
Use `ServerCompatibility` with the version from `CheckServerStatus`; see the
[compatibility guide](Documentation/compatibility.md) for operation gates and prerelease scope.

## Requirements

- Swift 6.0+
- iOS 16+, macOS 13+, tvOS 16+, watchOS 9+, visionOS 1+
- An `audiobookshelf` server in the supported range

## Installation

Add the package with Swift Package Manager:

```swift
dependencies: [
    .package(
        url: "https://github.com/JamesRagnar/audiobookshelf-api-swift.git",
        from: "3.0.0"
    )
]
```

Then add the product to your target:

```swift
dependencies: [
    .product(name: "AudiobookshelfAPI", package: "audiobookshelf-api-swift")
]
```

Or in Xcode:

1. Open **File** → **Add Packages…**
2. Enter `https://github.com/JamesRagnar/audiobookshelf-api-swift.git`
3. Select the package version you need

## Usage

With your configured `serverURL` and application-owned authentication service:

```swift
import AudiobookshelfAPI
import RagnarNetworking

let client = APIClient(
    configuration: ServerConfiguration(url: serverURL),
    credentialSource: .refreshing(
        read: { try await myAuthService.readAccessToken() },
        refresh: { try await myAuthService.refresh() }
    )
)

let status = try await client.send(
    CheckServerStatus.self,
    .init()
)

let item = try await client.send(
    GetLibraryItem.self,
    .init(itemID: "item-id")
)
```

See the [integration guides](Documentation/README.md) for request flow, compatibility handling, socket integration, and package architecture.

## Documentation

- [Integration guides](Documentation/README.md)
- [Architecture and ownership](Documentation/architecture.md)
- [Requests and authentication](Documentation/requests.md)
- [Server compatibility](Documentation/compatibility.md)
- [Socket integration](Documentation/sockets.md)
- [Media progress](Documentation/media-progress.md)
- [Migrating earlier Swift APIs](Documentation/migration.md)
- [Contributing and code conventions](CONTRIBUTING.md)

## License

Apache License 2.0. See [LICENSE.txt](LICENSE.txt).
