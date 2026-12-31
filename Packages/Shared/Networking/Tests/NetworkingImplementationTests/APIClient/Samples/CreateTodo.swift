import Foundation
import NetworkingInterfaces

/// Body and response, with method, headers and timeout.
struct CreateTodo: APIRequest, APIRequestBodyEncoding, APIRequestResponseDecoding {
    typealias Response = Todo
    let title: String
    var url: URL { URL(string: "https://api.example.com/todos")! }
    var method: HTTPMethod { .post }
    var headers: [String: String] { ["Accept": "application/json"] }
    var timeout: TimeInterval? { 9 }
    var body: NewTodo { NewTodo(title: title) }
}
