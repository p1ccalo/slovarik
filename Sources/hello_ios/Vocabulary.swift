import Foundation

enum Level: String, CaseIterable, Identifiable, Sendable {
    case a1 = "A1", a2 = "A2", b1 = "B1", b2 = "B2", c1 = "C1"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .a1: "Начальный"
        case .a2: "Базовый"
        case .b1: "Средний"
        case .b2: "Выше среднего"
        case .c1: "Продвинутый"
        }
    }

    fileprivate var source: String {
        switch self {
        case .a1: wordsA1
        case .a2: wordsA2
        case .b1: wordsB1
        case .b2: wordsB2
        case .c1: wordsC1
        }
    }
}

struct Word: Identifiable, Hashable, Sendable {
    let english: String
    let russian: String
    let example: String
    let level: Level

    var id: String { english }
}

enum Vocabulary {
    static let byLevel: [Level: [Word]] = Dictionary(
        uniqueKeysWithValues: Level.allCases.map { ($0, parse($0)) }
    )
    static let all: [Word] = Level.allCases.flatMap { byLevel[$0] ?? [] }

    private static func parse(_ level: Level) -> [Word] {
        level.source.split(separator: "\n").compactMap { line in
            let parts = line.split(separator: "|").map(String.init)
            guard parts.count == 3 else { return nil }
            return Word(english: parts[0], russian: parts[1], example: parts[2], level: level)
        }
    }
}
