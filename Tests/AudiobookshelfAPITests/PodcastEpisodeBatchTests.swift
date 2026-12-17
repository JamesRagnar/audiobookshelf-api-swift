import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

@Suite
struct PodcastEpisodeBatchTests {

    private let selections = [
        PodcastEpisodeSelection(libraryItemId: "podcast-item-1", episodeId: "episode-2"),
        PodcastEpisodeSelection(libraryItemId: "podcast-item-2", episodeId: "episode-1")
    ]

    @Test
    func selectionRequestsUseEpisodeEnvelopeAndRetainPairOrder() throws {
        let get = BatchGetPodcastEpisodes.Request(episodes: selections)
        let download = BatchDownloadPodcastEpisodes.Request(episodes: selections)
        let delete = BatchDeletePodcastEpisodes.Request(episodes: selections)
        #expect(get.path == "/api/podcasts/episodes/batch/get")
        #expect(download.path == "/api/podcasts/episodes/batch/download")
        #expect(delete.path == "/api/podcasts/episodes/batch/delete")
        #expect(get.method == .post)
        #expect(download.method == .post)
        #expect(delete.method == .post)
        for data in [try encode(get.body), try encode(download.body), try encode(delete.body)] {
            let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            #expect(Set(object.keys) == ["episodes"])
            let pairs = try #require(object["episodes"] as? [[String: String]])
            #expect(pairs == [
                ["libraryItemId": "podcast-item-1", "episodeId": "episode-2"],
                ["libraryItemId": "podcast-item-2", "episodeId": "episode-1"]
            ])
        }
    }

    @Test
    func hardDeleteQueryDistinguishesOmittedFalseAndTrue() {
        #expect(BatchDeletePodcastEpisodes.Request(episodes: selections).queryItems == nil)
        #expect(BatchDeletePodcastEpisodes.Request(episodes: selections, hard: false).queryItems?["hard"] == "0")
        #expect(BatchDeletePodcastEpisodes.Request(episodes: selections, hard: true).queryItems?["hard"] == "1")
    }

    @Test
    func updateUsesBareArrayAndSharedPartialPayload() throws {
        let request = BatchUpdatePodcastEpisodes.Request(updates: [
            .init(libraryItemId: "podcast-item-1", episodeId: "episode-2", payload: .init(
                title: "", enclosure: .clear, publishedAt: 0,
                chapters: [.init(id: 0, start: 0, end: 1.5, title: "Opening")]
            )),
            .init(libraryItemId: "podcast-item-2", episodeId: "episode-1", payload: .init(chapters: []))
        ])
        #expect(request.path == "/api/podcasts/episodes/batch/update")
        #expect(request.method == .post)
        let array = try #require(JSONSerialization.jsonObject(with: encode(request.body)) as? [[String: Any]])
        #expect(array.count == 2)
        #expect(Set(array[0].keys) == ["libraryItemId", "episodeId", "payload"])
        let first = try #require(array[0]["payload"] as? [String: Any])
        #expect(Set(first.keys) == ["title", "enclosure", "publishedAt", "chapters"])
        #expect((first["title"] as? String)?.isEmpty == true)
        #expect(first["enclosure"] is NSNull)
        #expect(first["publishedAt"] as? Int == 0)
        let chapters = try #require(first["chapters"] as? [[String: Any]])
        #expect(chapters[0]["start"] as? Double == 0)
        let second = try #require(array[1]["payload"] as? [String: Any])
        #expect(Set(second.keys) == ["chapters"])
        #expect((second["chapters"] as? [Any])?.isEmpty == true)
    }

    @Test
    func emptyGetAndMutationCountsDoNotInventRequestedResults() throws {
        let get = try BatchGetPodcastEpisodes.handle((Data(#"{"episodes":[]}"#.utf8), response(200)))
        #expect(get.episodes.isEmpty)
        let update = try BatchUpdatePodcastEpisodes.handle((Data(#"{"success":true,"updates":0}"#.utf8), response(200)))
        #expect(update.success)
        #expect(update.updates == 0)
        let delete = try BatchDeletePodcastEpisodes.handle((Data(#"{"success":true,"removed":1}"#.utf8), response(200)))
        #expect(delete.success)
        #expect(delete.removed == 1)
    }

    @Test
    func downloadPreservesBinaryZipBytes() throws {
        let bytes = Data([0x50, 0x4b, 0x03, 0x04, 0x00, 0xff])
        let result = try BatchDownloadPodcastEpisodes.handle((bytes, response(200)))
        #expect(result == bytes)
    }

    @Test(arguments: [0, 1, 2, 3])
    func expandedGetDecodesTrackAndChapterVariants(variant: Int) throws {
        // PodcastEpisode.toOldJSONExpanded clones audioFile into audioTrack and overrides the
        // track's index/start/title/contentUrl. Batch get supplies the containing library-item ID.
        let metadata: [String: Any] = [
            "filename": "episode.mp3", "ext": ".mp3", "path": "/podcasts/episode.mp3",
            "relPath": "episode.mp3", "size": 10, "mtimeMs": 1, "ctimeMs": 1, "birthtimeMs": 0
        ]
        let audioFile: [String: Any] = [
            "index": 0, "ino": "123", "metadata": metadata, "addedAt": 1, "updatedAt": 2,
            "manuallyVerified": false, "exclude": false, "format": "MP3", "duration": 2.5,
            "chapters": [], "metaTags": [:], "mimeType": "audio/mpeg"
        ]
        var audioTrack = audioFile
        audioTrack.merge([
            "index": 1, "startOffset": 0, "title": "episode.mp3",
            "contentUrl": "/api/items/podcast-item-1/file/123"
        ]) { _, new in new }
        var episode: [String: Any] = [
            "libraryItemId": "podcast-item-1", "podcastId": "podcast-1", "id": "episode-2",
            "title": NSNull(), "enclosure": NSNull(), "audioFile": audioFile,
            "addedAt": 1, "updatedAt": 2, "audioTrack": audioTrack, "duration": 2.5, "size": 10,
            "chapters": [["title": "Opening", "start": 0]]
        ]
        if variant == 1 {
            episode["chapters"] = [["id": 0, "title": "Opening", "start": 0, "end": 2.5]]
        } else if variant == 2 {
            episode["chapters"] = NSNull()
        } else if variant == 3 {
            episode.removeValue(forKey: "chapters")
        }
        var otherEpisode = episode
        otherEpisode["id"] = "episode-1"
        let data = try JSONSerialization.data(withJSONObject: ["episodes": [episode, otherEpisode]])
        let result = try BatchGetPodcastEpisodes.handle((data, response(200)))
        #expect(result.episodes.map(\.id) == ["episode-2", "episode-1"])
        #expect(result.episodes[0].title == nil)
        #expect(result.episodes[0].enclosure == nil)
        #expect(result.episodes[0].audioTrack?.index == 1)
        #expect(result.episodes[0].audioTrack?.contentUrl == "/api/items/podcast-item-1/file/123")
        #expect(result.episodes[0].duration == 2.5)
        #expect(result.episodes[0].size == 10)
        let singleData = try JSONSerialization.data(withJSONObject: episode)
        let single = try GetPodcastEpisode.handle((singleData, response(200)))
        for decoded in [result.episodes[0], single] {
            if variant >= 2 {
                #expect(decoded.chapters == nil)
            } else {
                let chapter = try #require(decoded.chapters?.first)
                #expect(chapter.start == 0)
                #expect(chapter.title == "Opening")
                #expect(chapter.id == (variant == 1 ? 0 : nil))
                #expect(chapter.end == (variant == 1 ? 2.5 : nil))
            }
        }
    }

    @Test
    func minimalPodcastChapterUpdateOmitsAbsentIDAndEnd() throws {
        let request = UpdatePodcastEpisode.Request(
            podcastId: "podcast-item-1", episodeId: "episode-2",
            chapters: [.init(start: 0, title: "Opening")]
        )
        let object = try #require(JSONSerialization.jsonObject(with: encode(request.body)) as? [String: Any])
        let chapters = try #require(object["chapters"] as? [[String: Any]])
        #expect(Set(chapters[0].keys) == ["title", "start"])
        #expect(chapters[0]["start"] as? Double == 0)
        #expect(throws: DecodingError.self) {
            _ = try JSONDecoder().decode(BookChapter.self, from: Data(#"{"title":"Opening","start":0}"#.utf8))
        }
    }

    @Test(arguments: [400, 403, 500])
    func getMapsFailuresBeforeDecodingJSON(status: Int) throws {
        do {
            _ = try BatchGetPodcastEpisodes.handle((Data("Invalid payload".utf8), response(status)))
            Issue.record("Expected batch get failure")
        } catch let ResponseError.generic(body, snapshot, mapped) {
            #expect(snapshot.statusCode == status)
            #expect(body.stringValue == "Invalid payload")
            let expected: BatchGetPodcastEpisodes.AudiobookshelfError = status == 400 ? .badRequest :
                status == 403 ? .forbidden : .internalServerError
            #expect((mapped as? BatchGetPodcastEpisodes.AudiobookshelfError) == expected)
        }
    }

    @Test(arguments: [400, 403, 404, 500])
    func mutationAndDownloadMapFailuresBeforeDecodingJSON(status: Int) throws {
        let result = (data: Data("Batch failed".utf8), response: try response(status))
        do {
            _ = try BatchUpdatePodcastEpisodes.handle(result)
            Issue.record("Expected batch update failure")
        } catch let ResponseError.generic(_, snapshot, mapped) {
            #expect(snapshot.statusCode == status)
            let expected: BatchUpdatePodcastEpisodes.AudiobookshelfError = status == 400 ? .badRequest :
                status == 403 ? .forbidden : status == 404 ? .notFound : .internalServerError
            #expect((mapped as? BatchUpdatePodcastEpisodes.AudiobookshelfError) == expected)
        }
        do {
            _ = try BatchDeletePodcastEpisodes.handle(result)
            Issue.record("Expected batch delete failure")
        } catch let ResponseError.generic(_, snapshot, mapped) {
            #expect(snapshot.statusCode == status)
            let expected: BatchDeletePodcastEpisodes.AudiobookshelfError = status == 400 ? .badRequest :
                status == 403 ? .forbidden : status == 404 ? .notFound : .internalServerError
            #expect((mapped as? BatchDeletePodcastEpisodes.AudiobookshelfError) == expected)
        }
        do {
            _ = try BatchDownloadPodcastEpisodes.handle(result)
            Issue.record("Expected batch download failure")
        } catch let ResponseError.generic(_, snapshot, mapped) {
            #expect(snapshot.statusCode == status)
            let expected: BatchDownloadPodcastEpisodes.AudiobookshelfError = status == 400 ? .badRequest :
                status == 403 ? .forbidden : status == 404 ? .notFound : .internalServerError
            #expect((mapped as? BatchDownloadPodcastEpisodes.AudiobookshelfError) == expected)
        }
    }

    private func encode(_ value: some Encodable) throws -> Data {
        try JSONEncoder().encode(value)
    }

    private func response(_ status: Int) throws -> URLResponse {
        let url = try #require(URL(string: "https://example.com"))
        return try #require(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil))
    }

}
