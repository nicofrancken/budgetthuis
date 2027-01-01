import Foundation
import Testing
import NetworkingInterfaces
@testable import NetworkingImplementation

/// Sends a request through generic code that only knows `APIRequest`.
private func sendGenerically<R: APIRequest>(_ request: R, using client: some APIClient) async throws {
    try await client.send(request)
}

// MARK: - Tests

@Suite("JSONAPIClient")
struct JSONAPIClientTests {

    // MARK: Response

    @Test("Send with URL and response type returns decoded value")
    func sendWithURLAndResponseTypeReturnsDecodedValue() async throws {
        let env = Environment()
        env.httpClient.respond(200, #"{"id":1,"title":"Write tests"}"#)

        let todo = try await env.makeSut().send(GetTodo(id: 1))

        #expect(todo == Todo(id: 1, title: "Write tests"))
        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.url.absoluteString == "https://api.example.com/todos/1")
        #expect(sent.method == .get)
        #expect(sent.body == nil)
        #expect(sent.headers.isEmpty)
        #expect(sent.timeout == nil)
    }

    @Test("Send without response capability ignores payload")
    func sendWithoutResponseCapabilityIgnoresPayload() async throws {
        let env = Environment()
        env.httpClient.respond(200, "<html>not json</html>")

        try await env.makeSut().send(DeleteTodo(id: 3))

        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.method == .delete)
        #expect(sent.body == nil)
    }

    @Test("Send with no content status and no response capability does not throw")
    func sendWithNoContentStatusAndNoResponseCapabilityDoesNotThrow() async throws {
        let env = Environment()
        env.httpClient.respond(204)

        try await env.makeSut().send(DeleteTodo(id: 3))
    }

    @Test("Send with unused result does not throw")
    func sendWithUnusedResultDoesNotThrow() async throws {
        let env = Environment()
        env.httpClient.respond(200, #"{"id":1,"title":"a"}"#)

        try await env.makeSut().send(GetTodo(id: 1))
    }

    @Test("Send with mismatching payload throws invalid response body")
    func sendWithMismatchingPayloadThrowsInvalidResponseBody() async {
        let env = Environment()
        env.httpClient.respond(200, #"{"id":"one"}"#)

        await #expect(throws: APIError.invalidResponseBody) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }

    @Test("Send with empty payload and expected response throws invalid response body")
    func sendWithEmptyPayloadAndExpectedResponseThrowsInvalidResponseBody() async {
        let env = Environment()
        env.httpClient.respond(204)

        await #expect(throws: APIError.invalidResponseBody) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }

    @Test("Send with injected decoder decodes with that decoder")
    func sendWithInjectedDecoderDecodesWithThatDecoder() async throws {
        struct Snake: Decodable, Sendable, Equatable { let todoId: Int }
        struct GetSnake: APIRequest, APIRequestResponseDecoding {
            typealias Response = Snake
            var url: URL { URL(string: "https://api.example.com/snake")! }
        }
        let env = Environment()
        env.decoder.keyDecodingStrategy = .convertFromSnakeCase
        env.httpClient.respond(200, #"{"todo_id":7}"#)

        let value = try await env.makeSut().send(GetSnake())

        #expect(value == Snake(todoId: 7))
    }

    // MARK: Status

    @Test("Send with unsuccessful status throws unsuccessful error with payload")
    func sendWithUnsuccessfulStatusThrowsUnsuccessfulErrorWithPayload() async {
        let env = Environment()
        env.httpClient.respond(404, #"{"error":"missing"}"#)
        let expected = APIError.unsuccessful(statusCode: 404, body: Data(#"{"error":"missing"}"#.utf8))

        await #expect(throws: expected) { try await env.makeSut().send(GetTodo(id: 1)) }
        await #expect(throws: expected) { try await env.makeSut().send(DeleteTodo(id: 1)) }
    }

    @Test("Send with redirect status throws unsuccessful")
    func sendWithRedirectStatusThrowsUnsuccessful() async {
        let env = Environment()
        env.httpClient.respond(307)

        await #expect(throws: APIError.unsuccessful(statusCode: 307, body: Data())) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }

    // MARK: Body

    @Test("Send with body encodes JSON with content type method headers and timeout")
    func sendWithBodyEncodesJSONWithContentTypeMethodHeadersAndTimeout() async throws {
        let env = Environment()
        env.httpClient.respond(201, #"{"id":2,"title":"New"}"#)

        let todo = try await env.makeSut().send(CreateTodo(title: "New"))

        #expect(todo == Todo(id: 2, title: "New"))
        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.url.absoluteString == "https://api.example.com/todos")
        #expect(sent.method == .post)
        #expect(sent.headers["Content-Type"] == "application/json")
        #expect(sent.headers["Accept"] == "application/json")
        #expect(sent.timeout == 9)
        #expect(sent.body.flatMap { String(data: $0, encoding: .utf8) } == #"{"title":"New"}"#)
    }

    @Test("Send with body only request sends body and ignores response payload")
    func sendWithBodyOnlyRequestSendsBodyAndIgnoresResponsePayload() async throws {
        let env = Environment()
        env.httpClient.respond(202, "accepted")

        try await env.makeSut().send(PostPing())

        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.headers["Content-Type"] == "application/json")
        #expect(sent.body.flatMap { String(data: $0, encoding: .utf8) } == #"{"title":"ping"}"#)
    }

    @Test("Send with body encoding to empty object still sends body")
    func sendWithBodyEncodingToEmptyObjectStillSendsBody() async throws {
        let env = Environment()

        try await env.makeSut().send(PostEmptyObject())

        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.body.flatMap { String(data: $0, encoding: .utf8) } == "{}")
        #expect(sent.headers["Content-Type"] == "application/json")
    }

    @Test("Send through generic code still sends body")
    func sendThroughGenericCodeStillSendsBody() async throws {
        let env = Environment()

        try await sendGenerically(PostPing(), using: env.makeSut())

        #expect(env.httpClient.lastRequest?.body != nil)
    }

    @Test("Send with request content type keeps it whatever its case")
    func sendWithRequestContentTypeKeepsItWhateverItsCase() async throws {
        let env = Environment()

        try await env.makeSut().send(PostWithContentType())

        let headers = try #require(env.httpClient.lastRequest?.headers)
        #expect(headers == ["content-type": "application/vnd.api+json"])
    }

    @Test("Send with injected encoder encodes with that encoder")
    func sendWithInjectedEncoderEncodesWithThatEncoder() async throws {
        struct Camel: Encodable, Sendable { let todoTitle = "x" }
        struct PostCamel: APIRequest, APIRequestBodyEncoding {
            var url: URL { URL(string: "https://api.example.com/camel")! }
            var method: HTTPMethod { .post }
            var body: Camel { Camel() }
        }
        let env = Environment()
        env.encoder.keyEncodingStrategy = .convertToSnakeCase

        try await env.makeSut().send(PostCamel())

        #expect(env.httpClient.lastRequest?.body.flatMap { String(data: $0, encoding: .utf8) } == #"{"todo_title":"x"}"#)
    }

    @Test("Send with unencodable body throws invalid request body and sends nothing")
    func sendWithUnencodableBodyThrowsInvalidRequestBodyAndSendsNothing() async {
        let env = Environment()

        await #expect(throws: APIError.invalidRequestBody) {
            try await env.makeSut().send(PostUnencodable())
        }
        #expect(env.httpClient.requests.isEmpty)
    }

    // MARK: Transport

    @Test("Send when HTTP client fails propagates error unchanged")
    func sendWhenHTTPClientFailsPropagatesErrorUnchanged() async {
        let env = Environment()
        env.httpClient.queue(.failure(.timedOut))

        await #expect(throws: HTTPError.timedOut) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }
}

private struct Environment {
    let httpClient = MockHTTPClient()
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()

    func makeSut() -> JSONAPIClient {
        JSONAPIClient(httpClient: httpClient, encoder: encoder, decoder: decoder)
    }
}
