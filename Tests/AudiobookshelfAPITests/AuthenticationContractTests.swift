import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

@Suite
struct AuthenticationContractTests {

    @Test(arguments: [false, true])
    func loginSendsCredentialsAndDecodesDefaultLibrary(returnRefreshToken: Bool) async throws {
        let libraryID = returnRefreshToken ? "library-id" : nil
        let refreshToken = returnRefreshToken ? "issued-refresh" : nil
        let client = try client(
            body: authResponse(libraryID: libraryID, refreshToken: refreshToken)
        ) { request in
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/audiobookshelf/login")
            #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
            #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
            #expect(request.value(forHTTPHeaderField: "x-return-tokens") == returnRefreshToken.description)
            let body = try #require(request.httpBody)
            let credentials = try JSONDecoder().decode([String: String].self, from: body)
            #expect(credentials == ["username": "root", "password": ""])
        }

        let response = try await client.send(
            Login.self,
            .init(username: "root", password: "", returnRefreshToken: returnRefreshToken)
        )

        #expect(response.userDefaultLibraryID == libraryID)
        #expect(response.user.accessToken == "issued-access")
        #expect(response.user.refreshToken == refreshToken)
        #expect(response.source == "docker")
        #expect(response.ereaderDevices?.isEmpty == true)
    }

    @Test(arguments: [nil, "library-id"] as [String?])
    func refreshSendsTokenHeaderAndDecodesDefaultLibrary(libraryID: String?) async throws {
        let client = try client(
            body: authResponse(libraryID: libraryID, refreshToken: "rotated-refresh")
        ) { request in
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/audiobookshelf/auth/refresh")
            #expect(request.value(forHTTPHeaderField: "x-refresh-token") == "current-refresh")
            #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
            #expect(request.value(forHTTPHeaderField: "Content-Type") == nil)
            #expect(request.httpBody == nil)
        }

        let response = try await client.send(RefreshToken.self, .init(refreshToken: "current-refresh"))

        #expect(response.userDefaultLibraryID == libraryID)
        #expect(response.user.accessToken == "issued-access")
        #expect(response.user.refreshToken == "rotated-refresh")
    }

    @Test(arguments: [false, true])
    func logoutSendsScopeAndDecodesRedirect(allDevices: Bool) async throws {
        let redirectURL = allDevices ? "https://identity.example/logout" : nil
        let client = try client(body: """
        {"redirect_url": \(jsonStringOrNull(redirectURL))}
        """) { request in
            #expect(request.httpMethod == "POST")
            let url = try #require(request.url)
            #expect(url.path == "/audiobookshelf/logout")
            #expect(url.query == (allDevices ? "allDevices=1" : nil))
            #expect(request.value(forHTTPHeaderField: "x-refresh-token") == "current-refresh")
            #expect(request.value(forHTTPHeaderField: "Authorization") == nil)
            #expect(request.httpBody == nil)
        }

        let response = try await client.send(
            Logout.self,
            .init(refreshToken: "current-refresh", allDevices: allDevices)
        )

        #expect(response.redirectURL == redirectURL)
    }

    @Test
    func refreshPreservesUnauthorizedResponse() async throws {
        let body = #"{"error":"Refresh token expired"}"#
        let client = try client(body: body, statusCode: 401)

        do {
            _ = try await client.send(RefreshToken.self, .init(refreshToken: "expired"))
            Issue.record("Expected a 401 response error.")
        } catch let ResponseError.generic(responseBody, snapshot, mappedError) {
            #expect((mappedError as? RefreshToken.AudiobookshelfError) == .unauthorized)
            #expect(snapshot.statusCode == 401)
            #expect(responseBody.stringValue == body)
        }
    }

    @Test
    func rateLimitPreservesStatusBodyAndHeaders() async throws {
        let body = #"{"error":"Too many authentication requests"}"#
        let client = try client(body: body, statusCode: 429, headers: ["Retry-After": "60"])

        do {
            _ = try await client.send(RefreshToken.self, .init(refreshToken: "current-refresh"))
            Issue.record("Expected a 429 response error.")
        } catch let error as ResponseError {
            #expect(error.statusCode == 429)
            #expect(error.responseBodyString == body)
            #expect(error.header("Retry-After") == "60")
            #expect(error.isRetryable)
        }
    }

    private func client(
        body: String,
        statusCode: Int = 200,
        headers: [String: String] = [:],
        checkRequest: @escaping @Sendable (URLRequest) throws -> Void = { _ in }
    ) throws -> APIClient {
        let baseURL = try #require(URL(string: "https://shelf.example/audiobookshelf"))
        return APIClient(
            configuration: ServerConfiguration(url: baseURL),
            transport: StubTransport { request in
                try checkRequest(request)
                let url = try #require(request.url)
                let response = try #require(HTTPURLResponse(
                    url: url,
                    statusCode: statusCode,
                    httpVersion: nil,
                    headerFields: ["Content-Type": "application/json"].merging(headers) { _, supplied in supplied }
                ))
                return (Data(body.utf8), response)
            },
            credentialSource: .refreshing(
                read: {
                    Issue.record("Authentication endpoints must use their request credentials.")
                    return "unexpected-bearer-token"
                },
                refresh: {
                    Issue.record("Authentication endpoints must never refresh the credential source.")
                }
            )
        )
    }

    // Projection of Auth.getUserLoginResponsePayload with root permissions and v2.38.0 browser settings defaults.
    private func authResponse(libraryID: String?, refreshToken: String?) -> String {
        """
        {
          "user": {
            "id": "root", "username": "root", "email": null, "type": "root",
            "accessToken": "issued-access", "refreshToken": \(jsonStringOrNull(refreshToken)),
            "mediaProgress": [], "seriesHideFromContinueListening": [], "bookmarks": [],
            "isActive": true, "isLocked": false, "lastSeen": null, "createdAt": 1767225600000,
            "librariesAccessible": [], "itemTagsSelected": [], "hasOpenIDLink": false,
            "permissions": {
              "download": true, "update": true, "delete": true, "upload": true,
              "createEreader": true, "accessAllLibraries": true, "accessAllTags": true,
              "accessExplicitContent": true, "selectedTagsNotAccessible": false
            }
          },
          "userDefaultLibraryId": \(jsonStringOrNull(libraryID)),
          "serverSettings": {
            "id": "server-settings", "version": "2.38.0", "buildNumber": 1,
            "scannerFindCovers": false, "scannerCoverProvider": "google",
            "scannerParseSubtitle": false, "scannerPreferMatchedMetadata": false,
            "scannerDisableWatcher": false, "storeCoverWithItem": false, "storeMetadataWithItem": false,
            "metadataFileFormat": "json", "backupPath": "/metadata/backups",
            "rateLimitLoginRequests": 10, "rateLimitLoginWindow": 600000, "authActiveAuthMethods": ["local"],
            "backupSchedule": false, "backupsToKeep": 2, "maxBackupSize": 1,
            "loggerDailyLogsToKeep": 7, "loggerScannerLogsToKeep": 2, "homeBookshelfView": 1, "bookshelfView": 1,
            "podcastEpisodeSchedule": "0 * * * *", "sortingIgnorePrefix": false, "sortingPrefixes": ["the", "a"],
            "chromecastEnabled": false, "dateFormat": "MM/dd/yyyy", "timeFormat": "HH:mm",
            "language": "en-us", "logLevel": 2, "timeZone": "UTC"
          },
          "ereaderDevices": [],
          "Source": "docker"
        }
        """
    }

    private func jsonStringOrNull(_ value: String?) -> String {
        value.map { #""\#($0)""# } ?? "null"
    }

    private struct StubTransport: Transport {
        let respond: @Sendable (URLRequest) throws -> (Data, URLResponse)

        func data(for request: URLRequest) async throws -> (Data, URLResponse) {
            try respond(request)
        }
    }
}
