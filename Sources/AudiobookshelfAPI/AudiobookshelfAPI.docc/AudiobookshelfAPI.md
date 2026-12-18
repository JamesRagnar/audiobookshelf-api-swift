# ``AudiobookshelfAPI``

Integrate Audiobookshelf server requests and realtime events using native Swift types.

## Overview

Send the package's REST interfaces through `RagnarNetworking.APIClient`. Shared models describe server data, while ``ABSSocketSession`` manages Audiobookshelf authentication over a Socket.IO client. Your application owns server configuration, credential storage, persistence and playback policy.

Use ``CheckServerStatus`` and ``ServerCompatibility`` to evaluate the server before using version-dependent operations. Compatibility describes the overall server range; individual operations document their additional requirements.

For installation, authentication setup and lifecycle examples, see the [integration guides](https://github.com/JamesRagnar/audiobookshelf-api-swift/tree/main/Documentation).

## Topics

### Server and Authentication

- ``CheckServerStatus``
- ``ServerCompatibility``
- ``Login``
- ``RefreshToken``
- ``Logout``

### Libraries and Media

- ``GetAllLibraries``
- ``GetLibraryItems``
- ``GetLibraryItem``
- ``LibraryItem``
- ``Book``
- ``Podcast``

### Playback and Progress

- ``StartPlaybackSession``
- ``PlaybackSession``
- ``MediaProgress``
- ``PatchMediaProgress``
- ``NullableUpdate``

### Realtime Updates

- ``ABSSocketSession``
- ``ItemUpdatedEvent``
- ``UserItemProgressUpdated``
