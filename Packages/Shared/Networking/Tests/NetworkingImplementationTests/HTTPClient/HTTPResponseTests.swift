import Testing
import NetworkingInterfaces

@Suite("HTTPResponse")
struct HTTPResponseTests {
    @Test("only the 2xx statuses are a success", arguments: [
        (199, false), (200, true), (204, true), (299, true), (300, false), (404, false), (500, false),
    ])
    func isSuccess(status: Int, expected: Bool) {
        #expect(HTTPResponse(statusCode: status).isSuccess == expected)
    }

    @Test("a header is found whatever the case of its name")
    func headerLookupIgnoresCase() {
        let response = HTTPResponse(statusCode: 200, headers: ["Content-Type": "application/json"])

        #expect(response.value(forHeader: "content-type") == "application/json")
        #expect(response.value(forHeader: "CONTENT-TYPE") == "application/json")
    }

    @Test("a header that is not there is nil")
    func missingHeader() {
        #expect(HTTPResponse(statusCode: 200).value(forHeader: "X-Missing") == nil)
    }
}
