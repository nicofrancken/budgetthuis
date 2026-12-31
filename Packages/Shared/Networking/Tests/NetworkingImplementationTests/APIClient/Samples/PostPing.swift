import Foundation
import NetworkingInterfaces

/// Body only.
struct PostPing: APIRequest, APIRequestBodyEncoding {
    var url: URL { URL(string: "https://api.example.com/ping")! }
    var method: HTTPMethod { .post }
    var body: NewTodo { NewTodo(title: "ping") }
}
