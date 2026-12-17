import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

struct AdministrationAuditRegressionTests {

    @Test
    func filesystemLevelIsAnOptionalEchoAndInvalidPathsPreserveTypedFailure() throws {
        let request = BrowseFilesystem.Request(path: "/books", level: 0)
        #expect(request.queryItems?["level"] == "0")
        #expect(BrowseFilesystem.Request().queryItems == nil)
        do {
            _ = try MaintainedContractFixtures.response(BrowseFilesystem.self, "Invalid path", status: 400)
            Issue.record("Expected filesystem path validation failure")
        } catch let ResponseError.generic(body, snapshot, error) {
            #expect(snapshot.statusCode == 400)
            #expect(body.stringValue == "Invalid path")
            #expect(error as? BrowseFilesystem.AudiobookshelfError == .badRequest)
        }
    }

    @Test
    func backupPathUsesServerKey() throws {
        let backupPath = "/metadata/custom backups"
        let request = UpdateBackupPath.Request(backupPath: backupPath)
        let body = try MaintainedContractFixtures.encoded(request.body)

        #expect(body["path"] as? String == backupPath)
        #expect(body["backupPath"] == nil)
    }

    @Test
    func backupFilenameNeedsAStem() {
        #expect(throws: UploadBackup.Request.ValidationError.invalidFilename) {
            try UploadBackup.Request(backupFile: Data([0]), filename: ".audiobookshelf")
        }
    }

    @Test
    func customMetadataProviderIncludesMediaTypeAndAuthorizationValue() throws {
        let request = AddCustomMetadataProvider.Request(
            name: "Example",
            url: "https://example.invalid/metadata",
            mediaType: .book,
            authHeaderValue: "Example credential"
        )
        let body = try MaintainedContractFixtures.encoded(request.body)

        #expect(body["name"] as? String == "Example")
        #expect(body["url"] as? String == "https://example.invalid/metadata")
        #expect(body["mediaType"] as? String == "book")
        #expect(body["authHeaderValue"] as? String == "Example credential")
    }

    @Test
    func hlsFileRequestDoesNotDeclareBearerAuthentication() {
        let request = GetHLSStreamFile.Request(streamId: "stream-id", file: "output.m3u8")

        #expect(request.path == "/hls/stream-id/output.m3u8")
        #expect(request.authentication == nil)
    }

    @Test
    func emailSettingsKeepsOmissionDistinctFromClearing() throws {
        let request = UpdateEmailSettings.Request(update: .init(
            port: .null,
            rejectUnauthorized: false,
            pass: .null
        ))
        let body = try MaintainedContractFixtures.encoded(request.body)

        #expect(body["port"] is NSNull)
        #expect(body["pass"] is NSNull)
        #expect(body["rejectUnauthorized"] as? Bool == false)
        #expect(body["host"] == nil)
    }

    @Test
    func passwordlessRootSendsExplicitNullPasswords() throws {
        let request = UpdatePassword.Request(currentPassword: nil, newPassword: nil)
        let body = try MaintainedContractFixtures.encoded(request.body)

        #expect(body["password"] is NSNull)
        #expect(body["newPassword"] is NSNull)
    }

    @Test
    func invalidPasswordChangeResponseDoesNotReportSuccess() {
        #expect(throws: ResponseError.self) {
            try MaintainedContractFixtures.response(UpdatePassword.self, "{\"success\":")
        }
    }

    @Test
    func notificationEventExamplesKeepNumericValues() throws {
        let json = """
        {"events":[{"name":"onRSSFeedFailed","requiresLibrary":true,
        "description":"RSS failed","descriptionKey":"NotificationOnRSSFeedFailedDescription",
        "variables":["title","numFailed"],"defaults":{"title":"RSS failed","body":"{{numFailed}}"},
        "testData":{"title":"Test RSS Feed","feedUrl":"https://example.com/rss","numFailed":3}}]}
        """
        let response = try MaintainedContractFixtures.response(GetNotificationData.self, json)
        let event = try #require(response.events.first)
        guard case .number(let count) = event.testData["numFailed"] else {
            Issue.record("Expected numeric numFailed from server notification definitions")
            return
        }
        guard case .string(let title) = event.testData["title"] else {
            Issue.record("Expected string title from server notification definitions")
            return
        }
        #expect(count == 3)
        #expect(title == "Test RSS Feed")
    }

    @Test
    func notificationScopeCanBeExplicitlyCleared() throws {
        let request = UpdateNotification.Request(
            notificationId: "notification-id", libraryScope: .null,
            eventName: "onTest", urls: ["example://test"],
            titleTemplate: "Test", bodyTemplate: "Test body", enabled: false
        )
        let body = try MaintainedContractFixtures.encoded(request.body)
        #expect(body["id"] as? String == "notification-id")
        #expect(body["libraryId"] is NSNull)
        #expect(body["enabled"] as? Bool == false)
    }

    @Test
    func encodingAndEmbeddingOptionsReachServerQueries() {
        let encode = EncodeLibraryItemM4B.Request(itemId: "item", bitrate: "128k", codec: "aac", channels: 2)
        let encodeQuery = Dictionary(uniqueKeysWithValues: (encode.queryItems ?? []).map { ($0.name, $0.value) })
        #expect(encodeQuery["bitrate"] == "128k")
        #expect(encodeQuery["codec"] == "aac")
        #expect(encodeQuery["channels"] == "2")
        let embed = EmbedLibraryItemMetadata.Request(itemId: "item", backup: true, forceEmbedChapters: false)
        let embedQuery = Dictionary(uniqueKeysWithValues: (embed.queryItems ?? []).map { ($0.name, $0.value) })
        #expect(embedQuery["backup"] == "1")
        #expect(embedQuery["forceEmbedChapters"] == "0")
        let batch = BatchEmbedMetadata.Request(libraryItemIds: ["item"], backup: false, forceEmbedChapters: true)
        let batchQuery = Dictionary(uniqueKeysWithValues: (batch.queryItems ?? []).map { ($0.name, $0.value) })
        #expect(batchQuery["backup"] == "0")
        #expect(batchQuery["forceEmbedChapters"] == "1")
    }

    @Test
    func userListeningStatisticsDecodeItemAggregates() throws {
        let json = """
        {"totalTime":12,"items":{"item":{"id":"item","timeListening":12,
        "mediaMetadata":{"title":"Example","authors":[],"narrators":[],"series":[],"genres":[],"explicit":false}}},
        "days":{"2026-12-05":12},"dayOfWeek":{"Saturday":12},"today":12,"recentSessions":[]}
        """
        let response = try MaintainedContractFixtures.response(GetUserListeningStats.self, json)
        let item = try #require(response.items["item"])
        #expect(item.id == "item")
        #expect(item.timeListening == 12)
    }

    @Test
    func queuedMetadataTasksExposeServerTaskDetails() throws {
        let json = """
        {"tasks":[],"queuedTaskData":{"embedMetadata":[{"libraryItemId":"item",
        "audioFiles":[{"index":1,"ino":"123","filename":"book.mp3","path":"/books/book.mp3",
        "cachePath":"/metadata/cache/book.mp3","duration":12}],"metadataObject":{"title":"Example"},
        "itemCachePath":"/metadata/cache/item","chapters":null,"mimeType":"audio/mpeg",
        "options":{"forceEmbedChapters":false,"backupFiles":true}}]}}
        """
        let response = try MaintainedContractFixtures.response(GetTasks.self, json)
        let task = try #require(response.queuedTaskData?.embedMetadata.first)
        #expect(task.audioFiles?.count == 1)
        #expect(task.itemCachePath == "/metadata/cache/item")
        #expect(task.options?["backupFiles"] == true)
        #expect(task.options?["forceEmbedChapters"] == false)
        #expect(task.chapters == nil)
    }

}
