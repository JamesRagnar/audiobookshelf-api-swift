//
//  Book.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-18.
//

public struct Book {

    /// The ID of the book.
    public let id: String

    /// The ID of the library item that contains the book.
    /// - Note: Book Minified - Removed Attribute
    public let libraryItemId: String?

    /// The book's metadata.
    /// - Note: Book Minified - metadata is Book Metadata Minified
    /// - Note: Book Expanded - metadata is Book Metadata Expanded
    public let metadata: BookMetadata

    /// The absolute path on the server of the cover file. Will be null if there is no cover.
    public let coverPath: String?

    /// The book's tags.
    public let tags: [String]

    /// The book's audio files.
    /// - Note: Book Minified - Removed Attribute
    public let audioFiles: [AudioFile]?

    /// The book's chapters.
    /// - Note: Book Minified - Removed Attribute
    public let chapters: [BookChapter]?

    /// The book's ebook file. Null when no ebook file is associated with the book.
    /// - Note: Book Minified - Removed Attribute
    public let ebookFile: EBookFile?

    // MARK: Book Minified

    /// The number of tracks the book's audio files have.
    /// - Note: Book Minified - Added Attribute
    public let numTracks: Int?

    /// The number of audio files the book has.
    /// - Note: Book Minified - Added Attribute
    public let numAudioFiles: Int?

    /// The number of chapters the book has.
    /// - Note: Book Minified - Added Attribute
    public let numChapters: Int?

    /// The ebook format, when an ebook file is associated with the book.
    /// - Note: Book Minified - Added Attribute
    public let ebookFormat: String?

    // MARK: Book Expanded

    /// The book's audio tracks from the audio files.
    /// - Note: Book Expanded - Added Attribute
    public let tracks: [AudioTrack]?

    // MARK: Book Minified + Expanded

    /// The total length (in seconds) of the book.
    /// - Note: Book Minified - Added Attribute
    /// - Note: Book Expanded - Added Attribute
    public let duration: Float?

    /// The total size (in bytes) of the book.
    /// - Note: Book Minified - Added Attribute
    /// - Note: Book Expanded - Added Attribute
    public let size: Int?

}

extension Book: Decodable {}
extension Book: Sendable {}
