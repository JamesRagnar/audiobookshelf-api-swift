import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

@Suite
struct SearchChaptersTests {

    @Test
    func requestUsesAudibleIdentifiers() throws {
        let request = SearchChapters.Request(asin: "B012345678", region: "UK")
        let context = RequestContext(
            configuration: ServerConfiguration(url: try #require(URL(string: "https://example.test"))),
            credential: "token"
        )
        let httpRequest = try URLRequest(interfaceRequest: request, context: context)
        let url = try #require(httpRequest.url)
        let query = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)

        #expect(query.first { $0.name == "asin" }?.value == "B012345678")
        #expect(query.first { $0.name == "region" }?.value == "UK")
        #expect(query.allSatisfy { $0.name != "q" && $0.name != "libraryId" })
    }

    @Test(arguments: [
        #"{"asin":"B012345678","chapters":[{"title":"Opening","startOffsetMs":0}]}"#,
        #"{"error":"Invalid ASIN","stringKey":"MessageInvalidAsin"}"#
    ])
    func forwardsProviderAndSuccessStatusErrorJSON(_ json: String) throws {
        let response = try JSONDecoder().decode(SearchChapters.Response.self, from: Data(json.utf8))
        guard case .object(let object) = response else {
            Issue.record("Expected provider or error object")
            return
        }
        #expect(object["chapters"] != nil || object["error"] != nil)
    }

}
