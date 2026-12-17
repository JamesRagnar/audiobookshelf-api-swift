import AudiobookshelfAPI
import Foundation
import Testing

@Suite
struct SocketPayloadAuditTests {

    @Test
    func streamedCoverResultsContainProviderBatches() throws {
        let json = #"""
        {
          "requestId": "request-1",
          "provider": "google",
          "covers": [
            "https://example.test/1",
            "https://example.test/2"
          ],
          "total": 2
        }
        """#
        let result = try JSONDecoder().decode(CoverSearchResult.Schema.self, from: Data(json.utf8))
        #expect(result.requestId == "request-1")
        #expect(result.covers == ["https://example.test/1", "https://example.test/2"])
        #expect(result.total == 2)
        #expect(result.cover == "https://example.test/1")
    }

    @Test
    func malformedCoverRequestsCanFailWithoutAnID() throws {
        let result = try JSONDecoder().decode(
            CoverSearchError.Schema.self, from: Data(#"{"error":"Invalid request parameters"}"#.utf8)
        )
        #expect(result.requestId == nil)
        #expect(result.error == "Invalid request parameters")
    }

    @Test
    func managerFailureCanOmitProviderErrorMessage() throws {
        let result = try JSONDecoder().decode(
            CoverSearchProviderError.Schema.self,
            from: Data(#"{"requestId":"request-1","provider":"Search failed"}"#.utf8)
        )
        #expect(result.error == nil)
    }
}
