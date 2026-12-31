import Foundation

/// A body that encodes to an empty object is still a body and is still sent.
struct EmptyObject: Encodable, Sendable {}
