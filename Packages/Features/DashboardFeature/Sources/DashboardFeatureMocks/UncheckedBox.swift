import Foundation

/// URLProtocol instances are driven from URLSession's own threads; this carries one into a Task.
struct UncheckedBox<Value>: @unchecked Sendable {
    let value: Value
}
