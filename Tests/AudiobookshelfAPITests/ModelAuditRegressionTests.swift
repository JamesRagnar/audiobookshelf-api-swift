import AudiobookshelfAPI
import Foundation
import Testing

struct ModelAuditRegressionTests {

    @Test(arguments: ["database", "custom-library-icon"])
    func libraryPreservesServerIconName(iconName: String) throws {
        let json = """
        {
          "id":"library-id","name":"Books","folders":[],"displayOrder":1,"icon":"\(iconName)",
          "mediaType":"book","provider":"google","settings":{"coverAspectRatio":1,"disableWatcher":false},
          "lastScan":null,"lastScanVersion":null,"createdAt":1651406400000,"lastUpdate":1651406400000
        }
        """
        let library = try JSONDecoder().decode(Library.self, from: Data(json.utf8))

        #expect(library.iconName == iconName)
        #expect(library.icon == (iconName == "database" ? .database : nil))
    }

    @Test
    func emailSettingsDecodeTLSAndDeviceSettings() throws {
        let json = """
        {
          "id":"email-settings","host":"smtp.example.test","port":465,"secure":true,
          "rejectUnauthorized":false,"user":null,"pass":null,"fromAddress":null,"testAddress":null,
          "ereaderDevices":[{"name":"Reader","email":"reader@example.test","availabilityOption":"adminOrUp"}]
        }
        """
        let settings = try JSONDecoder().decode(EmailSettings.self, from: Data(json.utf8))

        #expect(settings.id == "email-settings")
        #expect(settings.rejectUnauthorized == false)
        #expect(settings.ereaderDevices?.first?.name == "Reader")
    }

    @Test
    func streamProgressDecodesRangesAndIndividualSegments() throws {
        let json = #"{"stream":"stream-id","percent":"42.00%","chunks":[0,"3-5",8],"numSegments":12}"#
        let progress = try JSONDecoder().decode(StreamProgress.self, from: Data(json.utf8))

        #expect(progress.stream == "stream-id")
        #expect(progress.percent == "42.00%")
        #expect(progress.chunks == ["0", "3-5", "8"])
        #expect(progress.numSegments == 12)
    }

    @Test
    func backupListDecodesArchiveWithMissingKeyAndVersion() throws {
        let json = """
        {
          "backups": [
            {
              "id":"2022-05-01T1200","key":null,"serverVersion":null,"backupDirPath":"/metadata/backups",
              "datePretty":"Sun, May 1 2022 12:00","fullPath":"/metadata/backups/2022-05-01T1200.audiobookshelf",
              "path":"backups/2022-05-01T1200.audiobookshelf","filename":"2022-05-01T1200.audiobookshelf",
              "fileSize":500,"createdAt":1651406400000
            }
          ],
          "backupLocation":"/metadata/backups","backupPathEnvSet":false
        }
        """
        let response = try JSONDecoder().decode(BackupsResponse.self, from: Data(json.utf8))
        let backup = try #require(response.backups.first)

        #expect(backup.id == "2022-05-01T1200")
        #expect(backup.key == nil)
        #expect(backup.serverVersion == nil)
    }

    @Test(arguments: [true, false])
    func generatedRSSFeedEpisodeDecodesBooleanExplicit(explicit: Bool) throws {
        let json = """
        {"id":"episode-id","title":null,"description":null,
         "enclosure":{"url":"/feed/books/item/episode-id/media.mp3","size":1234,"type":"audio/mpeg"},
         "pubDate":"Fri, 04 Feb 2015 00:00:00 GMT","link":"/item/book-id","author":null,
         "explicit":\(explicit),"duration":1.25,"season":null,"episode":null,"episodeType":null,
         "fullPath":"/books/audio.mp3"}
        """
        let episode = try JSONDecoder().decode(RSSFeedEpisode.self, from: Data(json.utf8))

        #expect(episode.explicit == explicit)
        #expect(episode.duration == 1.25)
        #expect(episode.enclosure.url == "/feed/books/item/episode-id/media.mp3")
        #expect(episode.enclosure.size == 1234)
        #expect(episode.enclosure.length == nil)
    }

    @Test
    func generatedRSSMetadataAllowsUntitledItem() throws {
        let json = #"{"title":null,"description":null,"preventIndexing":true,"ownerName":null,"ownerEmail":null}"#
        let metadata = try JSONDecoder().decode(RSSFeedMetadata.self, from: Data(json.utf8))

        #expect(metadata.title == nil)
        #expect(metadata.preventIndexing)
    }

    @Test
    func historicalSessionDeviceAllowsMissingAssociation() throws {
        let device = try JSONDecoder().decode(DeviceInfo.self, from: Data("{}".utf8))

        #expect(device.id == nil)
        #expect(device.deviceId == nil)
        #expect(device.clientName == nil)
    }

    @Test
    func customBookProviderMatchAllowsOmittedTitle() throws {
        let json = #"{"author":"Author","duration":1.25,"series":[{"series":"Series","sequence":"0.5"}]}"#
        let result = try JSONDecoder().decode(ExternalBookSearchResult.self, from: Data(json.utf8))

        #expect(result.title == nil)
        #expect(result.author == "Author")
        #expect(result.duration == 1.25)
        #expect(result.series?.first?.sequence == "0.5")
    }

    @Test
    func authorUpdateCanClearName() throws {
        let json = #"""
        {
          "id": "author-id",
          "name": null,
          "libraryId": "library-id",
          "asin": null,
          "description": null,
          "imagePath": null,
          "addedAt": 1,
          "updatedAt": 2
        }
        """#
        let author = try JSONDecoder().decode(Author.self, from: Data(json.utf8))

        #expect(author.name == nil)
        #expect(author.libraryId == "library-id")
    }

    @Test(arguments: [#"{"sdkVersion":31}"#, #"{"sdkVersion":"31"}"#])
    func sessionDeviceNormalizesLegacyNumericSDKVersion(json: String) throws {
        let device = try JSONDecoder().decode(DeviceInfo.self, from: Data(json.utf8))

        #expect(device.sdkVersion == "31")
    }

    @Test
    func storedDeviceAllowsNullableClientAndUserFields() throws {
        let json = #"""
        {
          "id": "device-id",
          "deviceId": "client-device",
          "userId": null,
          "ipAddress": null,
          "deviceName": null,
          "clientName": null
        }
        """#
        let device = try JSONDecoder().decode(Device.self, from: Data(json.utf8))

        #expect(device.id == "device-id")
        #expect(device.userId == nil)
        #expect(device.ipAddress == nil)
        #expect(device.deviceName == nil)
        #expect(device.clientName == nil)
    }

    @Test(arguments: [0.0, 0.5, 1.0])
    func serverSettingsPreserveFractionalBackupSize(size: Double) throws {
        let json = """
        {"id":"server-settings","scannerFindCovers":false,"scannerCoverProvider":"google",
         "scannerParseSubtitle":false,"scannerPreferMatchedMetadata":false,"scannerDisableWatcher":false,
         "storeCoverWithItem":false,"storeMetadataWithItem":false,"metadataFileFormat":"json",
         "rateLimitLoginRequests":10,"rateLimitLoginWindow":600000,"backupSchedule":false,
         "backupsToKeep":2,"maxBackupSize":\(size),"loggerDailyLogsToKeep":7,"loggerScannerLogsToKeep":2,
         "homeBookshelfView":0,"bookshelfView":0,"podcastEpisodeSchedule":"0 * * * *",
         "sortingIgnorePrefix":false,"sortingPrefixes":["the","a"],"chromecastEnabled":false,
         "dateFormat":"MM/dd/yyyy","timeFormat":"HH:mm","language":"en-us","logLevel":2,"version":"2.38.0"}
        """
        let settings = try JSONDecoder().decode(ServerSettings.self, from: Data(json.utf8))

        #expect(settings.maxBackupSize == size)
        #expect(settings.backupSchedule == nil)
    }

}
