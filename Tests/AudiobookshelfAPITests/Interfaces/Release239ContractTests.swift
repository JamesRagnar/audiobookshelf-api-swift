import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

@Suite
struct Release239ContractTests {
    @Test
    func localSessionOwnershipDenialPreservesStatusAndBody() throws {
        let data = Data("Unauthorized".utf8)
        do {
            _ = try SyncLocalSession.handle((data: data, response: response(status: 403)))
            Issue.record("Expected ownership denial")
        } catch let error as ResponseError {
            #expect(error.statusCode == 403)
            #expect(error.responseData == data)
            guard case .generic(_, _, let underlying) = error else {
                Issue.record("Expected typed ownership error")
                return
            }
            #expect(underlying as? SyncLocalSession.AudiobookshelfError == .forbidden)
        }
    }

    @Test
    func eReaderPermissionDenialIsTyped() throws {
        do {
            _ = try UpdateUserEReaderDevices.handle((data: Data("Forbidden".utf8), response: response(status: 403)))
            Issue.record("Expected permission denial")
        } catch let error as ResponseError {
            guard case .generic(_, _, let underlying) = error else {
                Issue.record("Expected typed permission error")
                return
            }
            #expect(underlying as? UpdateUserEReaderDevices.AudiobookshelfError == .forbidden)
        }
    }

    @Test(arguments: ["Unauthorized", "User does not have access to this library item"])
    func localBatchPreservesMixedSuccessAndPermissionFailure(message: String) throws {
        let data = Data("""
        {"results":[
          {"id":"owned","success":true,"progressSynced":false},
          {"id":"denied","success":false,"statusCode":403,"error":"\(message)"},
          {"id":"missing","success":false,"error":"Library item not found"}
        ]}
        """.utf8)
        let result = try SyncLocalSessionsBatch.handle((data: data, response: response(status: 200)))
        #expect(result.results.count == 3)
        #expect(result.results[0].success)
        #expect(result.results[0].statusCode == nil)
        #expect(result.results[1].success == false)
        #expect(result.results[1].statusCode == 403)
        #expect(result.results[1].error == message)
        #expect(result.results[1].progressSynced == nil)
        #expect(result.results[2].statusCode == nil)
    }

    private func response(status: Int) throws -> HTTPURLResponse {
        let url = try #require(URL(string: "https://example.com"))
        return try #require(HTTPURLResponse(
            url: url,
            statusCode: status,
            httpVersion: nil,
            headerFields: nil
        ))
    }
}
