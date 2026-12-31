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

    @Test("a request that only declares a URL and a response type returns the decoded value")
    func decodesResponse() async throws {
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

    @Test("a request without a response capability ignores the payload")
    func ignoresPayload() async throws {
        let env = Environment()
        env.httpClient.respond(200, "<html>not json</html>")

        try await env.makeSut().send(DeleteTodo(id: 3))

        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.method == .delete)
        #expect(sent.body == nil)
    }

    @Test("an empty 204 is a success for a request without a response capability")
    func noContent() async throws {
        let env = Environment()
        env.httpClient.respond(204)

        try await env.makeSut().send(DeleteTodo(id: 3))
    }

    @Test("the decoded result can be ignored")
    func discardableResult() async throws {
        let env = Environment()
        env.httpClient.respond(200, #"{"id":1,"title":"a"}"#)

        try await env.makeSut().send(GetTodo(id: 1))
    }

    @Test("a payload that does not match the response type throws invalidResponseBody")
    func invalidPayload() async {
        let env = Environment()
        env.httpClient.respond(200, #"{"id":"one"}"#)

        await #expect(throws: APIError.invalidResponseBody) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }

    @Test("an empty payload for a request that expects a response throws invalidResponseBody")
    func emptyPayload() async {
        let env = Environment()
        env.httpClient.respond(204)

        await #expect(throws: APIError.invalidResponseBody) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }

    @Test("the injected decoder is used")
    func injectedDecoder() async throws {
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

    @Test("a non-2xx status throws unsuccessful with the server's payload, with or without a response capability")
    func unsuccessful() async {
        let env = Environment()
        env.httpClient.respond(404, #"{"error":"missing"}"#)
        let expected = APIError.unsuccessful(statusCode: 404, body: Data(#"{"error":"missing"}"#.utf8))

        await #expect(throws: expected) { try await env.makeSut().send(GetTodo(id: 1)) }
        await #expect(throws: expected) { try await env.makeSut().send(DeleteTodo(id: 1)) }
    }

    @Test("a redirect status is unsuccessful")
    func redirect() async {
        let env = Environment()
        env.httpClient.respond(307)

        await #expect(throws: APIError.unsuccessful(statusCode: 307, body: Data())) {
            try await env.makeSut().send(GetTodo(id: 1))
        }
    }

    // MARK: Body

    @Test("a body is encoded as JSON, with Content-Type, method, headers and timeout")
    func sendsJSONBody() async throws {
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

    @Test("a body-only request sends the body and ignores the response payload")
    func bodyOnly() async throws {
        let env = Environment()
        env.httpClient.respond(202, "accepted")

        try await env.makeSut().send(PostPing())

        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.headers["Content-Type"] == "application/json")
        #expect(sent.body.flatMap { String(data: $0, encoding: .utf8) } == #"{"title":"ping"}"#)
    }

    @Test("a body that encodes to an empty object is still sent")
    func emptyObjectBody() async throws {
        let env = Environment()

        try await env.makeSut().send(PostEmptyObject())

        let sent = try #require(env.httpClient.lastRequest)
        #expect(sent.body.flatMap { String(data: $0, encoding: .utf8) } == "{}")
        #expect(sent.headers["Content-Type"] == "application/json")
    }

    @Test("the body is still sent when the request reaches the client through generic code")
    func genericCode() async throws {
        let env = Environment()

        try await sendGenerically(PostPing(), using: env.makeSut())

        #expect(env.httpClient.lastRequest?.body != nil)
    }

    @Test("a Content-Type chosen by the request is kept, whatever its case")
    func keepsContentType() async throws {
        let env = Environment()

        try await env.makeSut().send(PostWithContentType())

        let headers = try #require(env.httpClient.lastRequest?.headers)
        #expect(headers == ["content-type": "application/vnd.api+json"])
    }

    @Test("the injected encoder is used")
    func injectedEncoder() async throws {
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

    @Test("a body that cannot be encoded throws invalidRequestBody and sends nothing")
    func unencodableBody() async {
        let env = Environment()

        await #expect(throws: APIError.invalidRequestBody) {
            try await env.makeSut().send(PostUnencodable())
        }
        #expect(env.httpClient.requests.isEmpty)
    }

    // MARK: Transport

    @Test("transport errors from the HTTP client propagate unchanged")
    func transportErrors() async {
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
