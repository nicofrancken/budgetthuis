import Foundation
import NetworkingInterfaces

struct PostWithContentType: APIRequest, APIRequestBodyEncoding {
    var url: URL { URL(string: "https://api.example.com/x")! }
    var method: HTTPMethod { .post }
    var headers: [String: String] { ["content-type": "application/vnd.api+json"] }
    var body: NewTodo { NewTodo(title: "a") }
}
