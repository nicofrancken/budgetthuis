import Foundation

struct Todo: Codable, Sendable, Equatable {
    let id: Int
    let title: String
}
