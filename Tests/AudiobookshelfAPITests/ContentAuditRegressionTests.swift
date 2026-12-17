import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

struct ContentAuditRegressionTests {

    @Test
    func playlistPermissionAndValidationFailuresKeepTypedErrors() throws {
        do {
            _ = try MaintainedContractFixtures.response(CreatePlaylist.self, "Forbidden", status: 403)
            Issue.record("Expected playlist create permission denial")
        } catch let ResponseError.generic(body, snapshot, error) {
            #expect(snapshot.statusCode == 403)
            #expect(body.stringValue == "Forbidden")
            #expect(error as? CreatePlaylist.AudiobookshelfError == .forbidden)
        }
        do {
            _ = try MaintainedContractFixtures.response(UpdatePlaylist.self, "Invalid items", status: 400)
            Issue.record("Expected playlist item validation failure")
        } catch let ResponseError.generic(body, snapshot, error) {
            #expect(snapshot.statusCode == 400)
            #expect(body.stringValue == "Invalid items")
            #expect(error as? UpdatePlaylist.AudiobookshelfError == .badRequest)
        }
    }

    @Test
    func authorPatchDistinguishesClearingFromOmission() throws {
        let request = UpdateAuthor.Request(
            authorId: "author-id", update: .init(description: .null, asin: .null)
        )
        let data = try JSONEncoder().encode(request.body)
        let value = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(value["name"] == nil)
        #expect(value["description"] is NSNull)
        #expect(value["asin"] is NSNull)
    }

    @Test
    func collectionPatchDoesNotRequireIgnoredLibraryOrName() throws {
        let request = UpdateCollection.Request(collectionID: "collection-id", update: .init(description: .null))
        let data = try JSONEncoder().encode(request.body)
        let value = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(value["libraryID"] == nil)
        #expect(value["name"] == nil)
        #expect(value["description"] is NSNull)
    }

    @Test("Create collection sends the server's libraryId key")
    func createCollectionLibraryID() throws {
        let request = CreateCollection.Request(
            libraryID: "library-1",
            name: "Favorite books",
            books: ["item-1"]
        )
        let json = try jsonBody(for: request)

        #expect(json["libraryId"] as? String == "library-1")
        #expect(json["libraryID"] == nil)
        #expect(json["books"] as? [String] == ["item-1"])
    }

    @Test("Batch playlist additions send items in a JSON object")
    func batchAddPlaylistItems() throws {
        let request = PlaylistBatchAddItems.Request(
            playlistID: "playlist-1",
            items: [
                .init(libraryItemId: "podcast-1", episodeId: "episode-1"),
                .init(libraryItemId: "book-1", episodeId: nil)
            ]
        )
        let json = try jsonBody(for: request)
        let items = try #require(json["items"] as? [[String: String]])

        #expect(items == [
            ["libraryItemId": "podcast-1", "episodeId": "episode-1"],
            ["libraryItemId": "book-1"]
        ])
    }

    @Test("Cover search sends title and podcast flag and decodes URL strings")
    func coverSearchContract() throws {
        let request = SearchCovers.Request(title: "A & B", podcast: true)
        let context = RequestContext(
            configuration: ServerConfiguration(url: try #require(URL(string: "https://example.test"))),
            credential: "token"
        )
        let httpRequest = try URLRequest(interfaceRequest: request, context: context)
        let url = try #require(httpRequest.url)
        let query = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query.first { $0.name == "title" }?.value == "A & B")
        #expect(query.first { $0.name == "podcast" }?.value == "1")
        #expect(query.allSatisfy { $0.name != "q" && $0.name != "asin" })

        let response = try JSONDecoder().decode(
            SearchCovers.Response.self,
            from: Data(#"{"results":["https://example.test/cover.jpg"]}"#.utf8)
        )
        #expect(response.results == ["https://example.test/cover.jpg"])
    }

    @Test("Media writes preserve actual metadata and explicit false options")
    func itemMutationInputs() throws {
        let request = MatchLibraryItem.Request(
            itemId: "item", provider: "google", overrideCover: false, overrideDetails: true
        )
        let json = try jsonBody(for: request)
        #expect(json["overrideCover"] as? Bool == false)
        #expect(json["overrideDetails"] as? Bool == true)

        let options = BatchQuickMatchLibraryItems.QuickMatchOptions(
            overrideCover: false, overrideDetails: true
        )
        let batch = try jsonBody(for: BatchQuickMatchLibraryItems.Request(libraryItemIds: ["item"], options: options))
        let encodedOptions = try #require(batch["options"] as? [String: Any])
        #expect(encodedOptions["overrideCover"] as? Bool == false)
        #expect(encodedOptions["overrideDetails"] as? Bool == true)
        #expect(encodedOptions["overrideExistingMetadata"] == nil)
    }

    @Test("Reordering libraries sends a bare array using newOrder")
    func reorderLibraryBody() throws {
        let request = ReorderLibraries.Request(libraries: [.init(id: "library-1", displayOrder: 2)])
        let context = RequestContext(
            configuration: ServerConfiguration(url: try #require(URL(string: "https://example.test"))),
            credential: "token"
        )
        let httpRequest = try URLRequest(interfaceRequest: request, context: context)
        let data = try #require(httpRequest.httpBody)
        let rows = try #require(JSONSerialization.jsonObject(with: data) as? [[String: Any]])
        #expect(rows.count == 1)
        #expect(rows.first?["id"] as? String == "library-1")
        #expect(rows.first?["newOrder"] as? Int == 2)
        #expect(rows.first?["displayOrder"] == nil)
    }

    @Test("Multiple item downloads use the required ids query")
    func multipleItemDownloadQuery() throws {
        let request = DownloadMultipleLibraryItems.Request(libraryId: "lib", libraryItemIds: ["one", "two"])
        let context = RequestContext(
            configuration: ServerConfiguration(url: try #require(URL(string: "https://example.test"))),
            credential: "token"
        )
        let httpRequest = try URLRequest(interfaceRequest: request, context: context)
        let url = try #require(httpRequest.url)
        let query = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        #expect(query.first { $0.name == "ids" }?.value == "one,two")
        #expect(query.allSatisfy { $0.name != "libraryItemIds" })
    }

    @Test("Podcast statistics omit author fields and may contain untitled items with no duration")
    func podcastStatistics() throws {
        let json = #"""
        {"totalItems":1,"totalGenres":0,"totalDuration":0,"numAudioTracks":0,"totalSize":0,
        "longestItems":[{"id":"item","title":null,"duration":null}],"largestItems":[],"genresWithCount":[]}
        """#
        let response = try JSONDecoder().decode(GetLibraryStats.Response.self, from: Data(json.utf8))
        #expect(response.totalAuthors == nil)
        #expect(response.authorsWithCount == nil)
        #expect(response.longestItems.first?.title == nil)
        #expect(response.longestItems.first?.duration == nil)
    }

    @Test("Book statistics preserve authors whose names were cleared")
    func bookStatisticsWithClearedAuthorName() throws {
        // AuthorController.update accepts null; authorFilters.getAuthorsWithCount forwards it unchanged.
        let json = #"""
        {"totalItems":2,"totalAuthors":2,"totalGenres":0,"totalDuration":120.5,"numAudioTracks":2,
        "totalSize":1000,"longestItems":[],"largestItems":[],"genresWithCount":[],
        "authorsWithCount":[{"id":"cleared-author","name":null,"count":1},
        {"id":"named-author","name":"Author","count":1}]}
        """#
        let response = try MaintainedContractFixtures.response(GetLibraryStats.self, json)
        let authors = try #require(response.authorsWithCount)

        #expect(response.totalAuthors == 2)
        #expect(authors.count == 2)
        #expect(authors[0].id == "cleared-author")
        #expect(authors[0].name == nil)
        #expect(authors[0].count == 1)
        #expect(authors[1].name == "Author")
    }

    @Test("Metadata removal omits removed when no files match")
    func metadataRemovalNoMatches() throws {
        let response = try JSONDecoder().decode(
            RemoveLibraryMetadataFiles.Response.self, from: Data(#"{"found":0}"#.utf8)
        )
        #expect(response.found == 0)
        #expect(response.removed == nil)
    }

    private func jsonBody(for request: some InterfaceRequest) throws -> [String: Any] {
        let url = try #require(URL(string: "https://example.test"))
        let context = RequestContext(configuration: ServerConfiguration(url: url), credential: "token")
        let httpRequest = try URLRequest(interfaceRequest: request, context: context)
        let body = try #require(httpRequest.httpBody)
        return try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
    }

}
