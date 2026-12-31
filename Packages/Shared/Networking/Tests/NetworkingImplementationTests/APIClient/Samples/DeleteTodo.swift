import Foundation
import NetworkingInterfaces

/// Neither body nor response.
struct DeleteTodo: APIRequest {
    let id: Int
    var url: URL { URL(string: "https://api.example.com/todos/\(id)")! }
    var method: HTTPMethod { .delete }
}
