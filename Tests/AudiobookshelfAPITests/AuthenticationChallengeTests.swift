import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

struct AuthenticationChallengeTests {

    @Test("Get all sessions refreshes the credential and retries after a 401")
    func retryAfterRefresh() async throws {
        let server = TestServer(
            responses: [
                .unauthorized,
                .init(
                    status: 200,
                    body: #"{"total":0,"numPages":0,"page":0,"itemsPerPage":10,"sessions":[]}"#,
                    headers: ["Content-Type": "application/json"]
                )
            ]
        )
        let client = try makeClient(
            server: server,
            source: .refreshing(read: { await server.readCredential() }, refresh: { await server.refresh() })
        )

        let response = try await client.send(GetAllSessions.self, .init())

        #expect(response.total == 0)
        #expect(response.sessions.isEmpty)
        #expect(await server.authorizationHeaders == ["Bearer original", "Bearer replacement"])
        #expect(await server.credentialReads == 2)
        #expect(await server.refreshes == 1)
    }

    @Test("Get all sessions maps a non-admin 404 without refreshing")
    func nonAdminDoesNotRefresh() async throws {
        let server = TestServer(responses: [.init(status: 404, body: "Not Found", headers: [:])])
        let client = try makeClient(
            server: server,
            source: .refreshing(read: { await server.readCredential() }, refresh: { await server.refresh() })
        )

        do {
            _ = try await client.send(GetAllSessions.self, .init())
            Issue.record("Expected a mapped 404")
        } catch let ResponseError.generic(_, snapshot, underlying) {
            #expect(snapshot.statusCode == 404)
            #expect((underlying as? GetAllSessions.AudiobookshelfError) == .notFound)
        }

        #expect(await server.authorizationHeaders == ["Bearer original"])
        #expect(await server.credentialReads == 1)
        #expect(await server.refreshes == 0)
    }

    @Test("Get all sessions surfaces a 401 without replay with a read-only credential")
    func readOnlyCredentialDoesNotRetry() async throws {
        let server = TestServer(responses: [.unauthorized])
        let client = try makeClient(server: server, source: .readOnly { await server.readCredential() })

        do {
            _ = try await client.send(GetAllSessions.self, .init())
            Issue.record("Expected an HTTP 401")
        } catch let ResponseError.unknownResponseCase(body, snapshot) {
            #expect(snapshot.statusCode == 401)
            #expect(body.stringValue == "Unauthorized")
            #expect(snapshot.headers.first { $0.key.lowercased() == "www-authenticate" }?.value == "Bearer")
        }

        #expect(await server.authorizationHeaders == ["Bearer original"])
        #expect(await server.credentialReads == 1)
    }

    private func makeClient(server: TestServer, source: CredentialSource) throws -> APIClient {
        let url = try #require(URL(string: "https://example.test/audiobookshelf"))
        return APIClient(configuration: ServerConfiguration(url: url), transport: server, credentialSource: source)
    }

    private actor TestServer: Transport {

        struct Reply {
            let status: Int
            let body: String
            let headers: [String: String]

            static let unauthorized = Self(
                status: 401,
                body: "Unauthorized",
                headers: ["WWW-Authenticate": "Bearer"]
            )
        }

        private var responses: ArraySlice<Reply>
        private var credential = "original"
        private(set) var authorizationHeaders: [String?] = []
        private(set) var credentialReads = 0
        private(set) var refreshes = 0

        init(responses: [Reply]) {
            self.responses = responses[...]
        }

        func data(for request: URLRequest) async throws -> (Data, URLResponse) {
            authorizationHeaders.append(request.value(forHTTPHeaderField: "Authorization"))
            let nextReply = responses.popFirst()
            let reply = try #require(nextReply, "Unexpected request")
            let url = try #require(request.url)
            let response = try #require(HTTPURLResponse(
                url: url,
                statusCode: reply.status,
                httpVersion: nil,
                headerFields: reply.headers
            ))
            return (Data(reply.body.utf8), response)
        }

        func readCredential() -> String {
            credentialReads += 1
            return credential
        }

        func refresh() {
            refreshes += 1
            credential = "replacement"
        }
    }
}
