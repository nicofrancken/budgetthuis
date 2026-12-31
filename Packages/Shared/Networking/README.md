# Networking

HTTP for the app's data layer, in two targets, so what a call *is* can be used without what *performs* it. Each
target has two folders, one per concern, so it is clear where a file belongs:

```
NetworkingImplementation ──► NetworkingInterfaces
```

| | `HTTPClient/` (bytes over HTTP) | `APIClient/` (typed JSON calls on top) |
|---|---|---|
| **`NetworkingInterfaces`** | `HTTPClient` (the protocol), `HTTPRequest`, `HTTPResponse`, `HTTPMethod`, `HTTPError` | `APIClient` (the protocol), `APIRequest`, `APIRequestBodyEncoding`, `APIRequestResponseDecoding`, `APIError` |
| **`NetworkingImplementation`** | `URLSessionHTTPClient` | `JSONAPIClient` |

`NetworkingImplementation` depends on `NetworkingInterfaces` and does not re-export it: a file that uses both imports
both. `NetworkingInterfaces` cannot depend on the implementation, which SwiftPM enforces. The tests are laid out the
same way, with what both folders share (`MockHTTPClient`) in `TestSupport/`.

```
your code ──► APIClient (JSONAPIClient) ──► HTTPClient (URLSessionHTTPClient) ──► network
```

One type per file, named after the type; extensions are `<Type>+<Topic>.swift`.

## HTTPClient

`HTTPClient` sends a request and returns the response, whatever its status code. `URLSessionHTTPClient` does it with
a `URLSession` (`.shared` by default; inject one to change timeouts, caching or to stub with a `URLProtocol`).
`URLError`s become `HTTPError` (`.cancelled`, `.timedOut`, `.transport`). There is no retrying, authorization or
redirect handling: wrap or replace the client when that is needed.

```swift
import NetworkingImplementation
import NetworkingInterfaces

let http: any HTTPClient = URLSessionHTTPClient()
let response = try await http.send(HTTPRequest(url: url))
```

## APIClient

Typed calls to JSON API endpoints, on top of an `HTTPClient`. The `HTTPClient` moves bytes; the `APIClient` adds the
JSON concerns: encoding the body, setting `Content-Type`, checking the status and decoding the response.

### Declaring requests

A request only has to say where it goes. Add capabilities by conforming to more protocols, in any combination:

| Protocol | Adds |
|---|---|
| `APIRequest` | `url` (required); `method` (`.get`), `headers` (none), `timeout` (transport default) |
| `APIRequestBodyEncoding` | an `Encodable` `body`, sent as JSON with `Content-Type: application/json` |
| `APIRequestResponseDecoding` | a `Decodable` `Response`, decoded from the JSON payload |

```swift
import Foundation
import NetworkingInterfaces

struct Todo: Codable, Sendable { let id: Int; let title: String }
struct NewTodo: Encodable, Sendable { let title: String }

// Response only
struct GetTodo: APIRequest, APIRequestResponseDecoding {
    typealias Response = Todo
    let id: Int
    var url: URL { URL(string: "https://api.example.com/todos/\(id)")! }
}

// Body and response
struct CreateTodo: APIRequest, APIRequestBodyEncoding, APIRequestResponseDecoding {
    typealias Response = Todo
    let title: String
    var url: URL { URL(string: "https://api.example.com/todos")! }
    var method: HTTPMethod { .post }
    var body: NewTodo { NewTodo(title: title) }
}

// Neither
struct DeleteTodo: APIRequest {
    let id: Int
    var url: URL { URL(string: "https://api.example.com/todos/\(id)")! }
    var method: HTTPMethod { .delete }
}
```

### Sending

```swift
import NetworkingImplementation
import NetworkingInterfaces

let client: any APIClient = JSONAPIClient(httpClient: URLSessionHTTPClient())

let todo = try await client.send(GetTodo(id: 1))               // returns Todo
let created = try await client.send(CreateTodo(title: "Ship")) // returns Todo
try await client.send(DeleteTodo(id: 1))                       // returns nothing
```

A request without `APIRequestResponseDecoding` succeeds on any 2xx and ignores the payload. A request with it
needs a payload that decodes, so an empty `204` is `APIError.invalidResponseBody`; declare such an endpoint
without the response capability.

For a different JSON strategy (snake case, date formats), pass a configured `encoder` / `decoder` to `JSONAPIClient`. The client shares those instances rather than copying them, so configure them first and leave them alone afterwards.

### Errors

| Error | When |
|---|---|
| `APIError.unsuccessful(statusCode:body:)` | status outside 2xx; the body holds the server's error payload |
| `APIError.invalidRequestBody` | the body could not be encoded; nothing was sent |
| `APIError.invalidResponseBody` | the payload is not valid JSON for `Response` |
| `HTTPError` | transport failures (no connection, timeout, cancelled), thrown by the `HTTPClient` unchanged |

### Testing

Both seams are protocols. Inject a fake `HTTPClient` into `JSONAPIClient` to test the JSON handling, or inject a
fake `APIClient` into the code that calls the API.
