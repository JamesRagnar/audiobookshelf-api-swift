//
//  Library.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-18.
//

public struct Library {

    /// The ID of the library. (Read Only)
    public let id: String

    /// The name of the library.
    public let name: String

    /// The folders that the library is composed of on the server.
    public let folders: [Folder]

    /// Display position of the library in the list of libraries. Must be >= 1.
    public let displayOrder: Int?

    /// The selected icon when the server's name matches a known icon.
    public var icon: Icon? { iconName.flatMap(Icon.init(rawValue:)) }

    /// The icon name stored by the server, including values outside the built-in icon list.
    public let iconName: String?

    /// The type of media that the library contains. Will be book or podcast. (Read Only)
    public let mediaType: MediaType

    /// Preferred metadata provider for the library. See Metadata Providers for a list of possible providers.
    public let provider: String?

    /// The settings for the library.
    public let settings: LibrarySettings

    /// The time (in ms since POSIX epoch) when the library was created. (Read Only)
    public let createdAt: Int

    /// The time (in ms since POSIX epoch) when the library was last updated. (Read Only)
    public let lastUpdate: Int

    /// The time (in ms since POSIX epoch) when the library was last scanned. Will be null if never scanned.
    public let lastScan: Int?

    /// The version of the scanner when the library was last scanned. Will be null if never scanned.
    public let lastScanVersion: String?

    private enum CodingKeys: String, CodingKey {
        case id, name, folders, displayOrder
        case iconName = "icon"
        case mediaType, provider, settings, createdAt, lastUpdate, lastScan, lastScanVersion
    }

}

public extension Library {

    enum MediaType: String {

        case book

        case podcast

    }

}

extension Library: Decodable {}
extension Library: Sendable {}

extension Library.MediaType: Decodable {}
extension Library.MediaType: Sendable {}
