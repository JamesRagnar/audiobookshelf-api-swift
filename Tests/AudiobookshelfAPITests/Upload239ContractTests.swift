import AudiobookshelfAPI
import Foundation
import RagnarNetworking
import Testing

/// Upload contracts from 2.39.0 MiscController.handleUpload and uploadPath.js.
@Suite
struct Upload239ContractTests {

    @Test(arguments: [true, false])
    func overwriteIsAnExplicitMultipartTextField(overwrite: Bool) throws {
        let request = try UploadFile.Request(
            fileData: Data([1]), filename: "book.m4b", mimeType: "audio/mp4",
            libraryId: "library", folderId: "folder", title: "title", overwrite: overwrite
        )
        let expected = "name=\"overwrite\"\r\n\r\n\(overwrite ? "true" : "false")\r\n"
        #expect(request.body.data.range(of: Data(expected.utf8)) != nil)
    }

    @Test
    func legacyUploadOmitsOverwrite() throws {
        let request = try UploadFile.Request(
            fileData: Data([1]), filename: "book.m4b", mimeType: "audio/mp4",
            libraryId: "library", folderId: "folder", title: "title"
        )
        #expect(request.body.data.range(of: Data("name=\"overwrite\"".utf8)) == nil)
    }

    @Test(arguments: [
        #"{"code":"UPLOAD_PATH_EXISTS","error":"File already exists"}"#,
        #"{"code":"UPLOAD_DUPLICATE_FILENAME","error":"Duplicate file name in upload"}"#,
        #"{"code":"UPLOAD_LIBRARY_ITEM_EXISTS","error":"Library item exists: Book","libraryItemTitle":"Book"}"#
    ])
    func uploadConflictsMapAndPreserveServerDetails(json: String) throws {
        let data = Data(json.utf8)
        do {
            _ = try UploadFile.handle((data: data, response: try response(status: 409)))
            Issue.record("Expected upload conflict")
        } catch let ResponseError.generic(body, snapshot, error) {
            #expect(snapshot.statusCode == 409)
            #expect(body.data == data)
            guard case UploadFile.AudiobookshelfError.conflict = error else {
                Issue.record("Expected declared conflict error")
                return
            }
        }
    }

    @Test
    func pathLookupFailureMapsToInternalError() throws {
        do {
            _ = try CheckPathExists.handle((
                data: Data("Internal Server Error".utf8), response: try response(status: 500)
            ))
            Issue.record("Expected path lookup failure")
        } catch let ResponseError.generic(_, snapshot, error) {
            #expect(snapshot.statusCode == 500)
            guard case CheckPathExists.AudiobookshelfError.internalError = error else {
                Issue.record("Expected declared internal error")
                return
            }
        }
    }

    private func response(status: Int) throws -> HTTPURLResponse {
        let url = try #require(URL(string: "https://example.com"))
        return try #require(HTTPURLResponse(
            url: url, statusCode: status,
            httpVersion: nil, headerFields: nil
        ))
    }

}
