import Foundation

// MARK: - Контент

struct Module: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let accent: String
    let lessons: [Lesson]

    var totalMinutes: Int {
        lessons.reduce(0) { $0 + $1.minutes }
    }
}

struct Lesson: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let summary: String
    let minutes: Int
    let blocks: [Block]
}

struct Block: Codable, Hashable {
    let kind: Kind
    let text: String?
    let items: [String]?
    let illustration: String?
    let caption: String?

    enum Kind: String, Codable {
        case paragraph
        case heading
        case bullets
        case numbered
        case warning
        case note
        case checklist
        case illustration

        init(from decoder: Decoder) throws {
            let raw = try decoder.singleValueContainer().decode(String.self)
            self = Kind(rawValue: raw) ?? .paragraph
        }
    }
}

struct QuizQuestion: Identifiable, Codable, Hashable {
    let id: String
    let question: String
    let options: [String]
    let correct: Int
    let explanation: String
}

struct ContentBundle: Codable {
    let modules: [Module]
    let quiz: [QuizQuestion]
}

// MARK: - Алгоритм

struct AlgorithmStep: Identifiable {
    let id: String
    let letter: String
    let title: String
    let prompt: String
    let options: [AlgorithmOption]
}

struct AlgorithmOption: Identifiable {
    let id: Int
    let text: String
    let isCorrect: Bool
    let feedback: String
}
