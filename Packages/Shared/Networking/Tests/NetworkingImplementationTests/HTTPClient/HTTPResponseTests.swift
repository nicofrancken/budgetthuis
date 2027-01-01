import Testing
import NetworkingInterfaces

@Suite("HTTPResponse")
struct HTTPResponseTests {
    @Test("Is success for each status code returns true only for success range", arguments: [
        (199, false), (200, true), (204, true), (299, true), (300, false), (404, false), (500, false),
    ])
    func isSuccessForEachStatusCodeReturnsTrueOnlyForSuccessRange(status: Int, expected: Bool) {
        #expect(HTTPResponse(statusCode: status).isSuccess == expected)
    }

    @Test("Value for header with different case returns value")
    func valueForHeaderWithDifferentCaseReturnsValue() {
        let response = HTTPResponse(statusCode: 200, headers: ["Content-Type": "application/json"])

        #expect(response.value(forHeader: "content-type") == "application/json")
        #expect(response.value(forHeader: "CONTENT-TYPE") == "application/json")
    }

    @Test("Value for header when header is missing returns nil")
    func valueForHeaderWhenHeaderIsMissingReturnsNil() {
        #expect(HTTPResponse(statusCode: 200).value(forHeader: "X-Missing") == nil)
    }
}
