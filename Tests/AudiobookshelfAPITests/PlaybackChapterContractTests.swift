import AudiobookshelfAPI
import Foundation
import Testing

@Suite
struct PlaybackChapterContractTests {

    @Test(arguments: [0, 2])
    func podcastPlaybackAcceptsChaptersWithoutIDOrEnd(playMethod: Int) throws {
        var object = try session(mediaType: "podcast", playMethod: playMethod)
        object["chapters"] = [["title": "Opening", "start": 0]]
        let data = try JSONSerialization.data(withJSONObject: object)
        let decoded = try StartEpisodePlaybackSession.handle((data, response()))
        guard case .podcast(let chapters) = decoded.chapters else {
            Issue.record("Expected podcast chapters selected by mediaType")
            return
        }
        #expect(chapters.count == 1)
        #expect(chapters[0].start == 0)
        #expect(chapters[0].title == "Opening")
        #expect(chapters[0].id == nil)
        #expect(chapters[0].end == nil)
        #expect(decoded.playMethod.rawValue == playMethod)
    }

    @Test(arguments: [0, 2])
    func bookPlaybackPreservesStrictChapters(playMethod: Int) throws {
        var object = try session(mediaType: "book", playMethod: playMethod)
        object["chapters"] = [["id": 4, "title": "Opening", "start": 0.5, "end": 2.5]]
        let data = try JSONSerialization.data(withJSONObject: object)
        let decoded = try StartPlaybackSession.handle((data, response()))
        guard case .book(let chapters) = decoded.chapters else {
            Issue.record("Expected book chapters selected by mediaType")
            return
        }
        #expect(chapters.count == 1)
        #expect(chapters[0].id == 4)
        #expect(chapters[0].start == 0.5)
        #expect(chapters[0].end == 2.5)
    }

    @Test(arguments: ["id", "end"])
    func bookPlaybackRejectsMissingRequiredChapterFields(field: String) throws {
        var chapter: [String: Any] = ["id": 4, "title": "Opening", "start": 0, "end": 2.5]
        chapter.removeValue(forKey: field)
        var object = try session(mediaType: "book")
        object["chapters"] = [chapter]
        let data = try JSONSerialization.data(withJSONObject: object)
        #expect(throws: (any Error).self) {
            try StartPlaybackSession.handle((data, response()))
        }
    }

    @Test(arguments: ["book", "podcast"], [0, 1, 2])
    func missingNullAndEmptyChaptersRemainDistinct(mediaType: String, variant: Int) throws {
        var object = try session(mediaType: mediaType)
        if variant == 1 {
            object["chapters"] = NSNull()
        } else if variant == 2 {
            object["chapters"] = []
        }
        let data = try JSONSerialization.data(withJSONObject: object)
        let decoded = try StartPlaybackSession.handle((data, response()))
        if variant < 2 {
            #expect(decoded.chapters == nil)
        } else {
            switch decoded.chapters {
            case .book(let chapters):
                #expect(mediaType == "book")
                #expect(chapters.isEmpty)

            case .podcast(let chapters):
                #expect(mediaType == "podcast")
                #expect(chapters.isEmpty)

            case nil:
                Issue.record("An empty array must retain its media-specific case")
            }
        }
    }

    @Test
    func publicBookShareDecodesBookChapters() throws {
        var playback = try session(mediaType: "book")
        playback["userId"] = NSNull()
        playback["libraryItem"] = NSNull()
        playback["coverAspectRatio"] = 1
        playback["chapters"] = [["id": 0, "title": "Opening", "start": 0, "end": 2.5]]
        var share = try #require(JSONSerialization.jsonObject(
            with: Data(MaintainedContractFixtures.share.utf8)
        ) as? [String: Any])
        share["playbackSession"] = playback
        let data = try JSONSerialization.data(withJSONObject: share)
        let decoded = try GetMediaShare.handle((data, response()))
        guard case .book(let chapters) = decoded.playbackSession.chapters else {
            Issue.record("Expected book chapters in playable public book share")
            return
        }
        #expect(chapters[0].id == 0)
        #expect(chapters[0].end == 2.5)
        #expect(decoded.playbackSession.userId == nil)
        #expect(decoded.playbackSession.coverAspectRatio == 1)
    }

    private func session(mediaType: String, playMethod: Int = 0) throws -> [String: Any] {
        var object = try #require(JSONSerialization.jsonObject(
            with: Data(MaintainedContractFixtures.session.utf8)
        ) as? [String: Any])
        object["mediaType"] = mediaType
        object["mediaMetadata"] = ["title": "Media", "genres": []]
        object["playMethod"] = playMethod
        object["serverVersion"] = "2.39.0"
        object["audioTracks"] = [[
            "index": 1, "startOffset": 0, "duration": 2.5, "title": "audio.mp3",
            "contentUrl": "/api/items/item-1/file/audio", "mimeType": "audio/mpeg"
        ]]
        if mediaType == "podcast" {
            object["episodeId"] = "episode-1"
            object["bookId"] = NSNull()
        }
        return object
    }

    private func response() throws -> URLResponse {
        let url = try #require(URL(string: "https://example.com"))
        return try #require(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
    }

}
