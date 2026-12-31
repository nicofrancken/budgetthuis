import Foundation
import NetworkingInterfaces

struct PostUnencodable: APIRequest, APIRequestBodyEncoding {
    var url: URL { URL(string: "https://api.example.com/x")! }
    var method: HTTPMethod { .post }
    var body: Unencodable { Unencodable() }
}
