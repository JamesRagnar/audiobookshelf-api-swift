//
//  StreamProgress.swift
//  AudiobookshelfAPI
//
//  Created by James Harquail on 2024-11-18.
//

public struct StreamProgress {

    /// The ID of the stream the progress is for.
    public let stream: String

    /// A human-readable percentage of transcode completion.
    public let percent: String

    /// The segment ranges and individual segment numbers that have been transcoded.
    /// The server sends individual segment numbers as integers, exposed here as decimal strings.
    public let chunks: [String]

    /// The total number of segments of the stream.
    public let numSegments: Int

    private enum CodingKeys: CodingKey {
        case stream, percent, chunks, numSegments
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        stream = try container.decode(String.self, forKey: .stream)
        percent = try container.decode(String.self, forKey: .percent)
        numSegments = try container.decode(Int.self, forKey: .numSegments)

        var wireChunks = try container.nestedUnkeyedContainer(forKey: .chunks)
        var decodedChunks: [String] = []
        while !wireChunks.isAtEnd {
            if let range = try? wireChunks.decode(String.self) {
                decodedChunks.append(range)
            } else {
                decodedChunks.append(String(try wireChunks.decode(Int.self)))
            }
        }
        chunks = decodedChunks
    }

}

extension StreamProgress: Decodable {}
extension StreamProgress: Sendable {}
