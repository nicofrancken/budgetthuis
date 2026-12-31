import Foundation
import NetworkingInterfaces

/// Response only.
struct GetTodo: APIRequest, APIRequestResponseDecoding {
    typealias Response = Todo
    let id: Int
    var url: URL { URL(string: "https://api.example.com/todos/\(id)")! }
}
