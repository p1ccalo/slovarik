import Foundation

enum Grade: CaseIterable, Sendable {
    case again, hard, good, easy
}

/// Состояние выученной карточки. У ещё не выученных слов его нет.
struct CardState: Codable, Equatable, Sendable {
    /// Во сколько раз растёт интервал после ответа «Хорошо».
    var ease: Double
    /// Интервал в днях; 0 — слово забыто и ждёт повторного заучивания.
    var interval: Int
    var due: Date
    var lapses: Int

    /// Слово считается закреплённым, когда интервал дорос до трёх недель.
    var isMastered: Bool { interval >= 21 }
}

/// Интервальное повторение по мотивам SM-2 — алгоритма, на котором вырос Anki.
enum Scheduler {
    static let minEase = 1.3
    static let maxInterval = 365

    static func firstState(alreadyKnown: Bool, now: Date, calendar: Calendar = .current) -> CardState {
        let interval = alreadyKnown ? 4 : 1
        return CardState(ease: 2.5, interval: interval,
                         due: dueDate(in: interval, from: now, calendar: calendar), lapses: 0)
    }

    static func next(_ state: CardState, grade: Grade, now: Date, calendar: Calendar = .current) -> CardState {
        var s = state
        if grade == .again {
            // Штрафуем один раз, а не за каждую ошибку в одной сессии.
            if s.interval > 0 {
                s.ease = max(minEase, s.ease - 0.2)
                s.lapses += 1
            }
            s.interval = 0
            s.due = now
            return s
        }

        if s.interval == 0 {
            s.interval = grade == .easy ? 3 : 1
        } else {
            let days = Double(s.interval)
            let hard = max(s.interval + 1, Int((days * 1.2).rounded()))
            let good = max(hard + 1, Int((days * s.ease).rounded()))
            let easy = max(good + 1, Int((days * s.ease * 1.3).rounded()))
            switch grade {
            case .hard:
                s.interval = hard
                s.ease = max(minEase, s.ease - 0.15)
            case .easy:
                s.interval = easy
                s.ease += 0.15
            default:
                s.interval = good
            }
        }
        s.interval = min(s.interval, maxInterval)
        s.due = dueDate(in: s.interval, from: now, calendar: calendar)
        return s
    }

    /// Карточки становятся доступны с начала дня, а не в минуту прошлого ответа.
    private static func dueDate(in days: Int, from now: Date, calendar: Calendar) -> Date {
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: days, to: today)
            ?? today.addingTimeInterval(Double(days) * 86_400)
    }
}

enum Streak {
    /// Число дней занятий подряд. Сегодняшний пропуск серию ещё не обрывает.
    static func length(activity: [String: Int], now: Date, calendar: Calendar = .current) -> Int {
        var day = calendar.startOfDay(for: now)
        if activity[key(day, calendar), default: 0] == 0 {
            day = previous(day, calendar)
        }
        var count = 0
        while activity[key(day, calendar), default: 0] > 0 {
            count += 1
            day = previous(day, calendar)
        }
        return count
    }

    static func key(_ date: Date, _ calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    private static func previous(_ day: Date, _ calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: -1, to: day) ?? day.addingTimeInterval(-86_400)
    }
}

/// «1 слово», «3 слова», «15 слов».
func plural(_ n: Int, _ one: String, _ few: String, _ many: String) -> String {
    let form: String
    switch (n % 10, n % 100) {
    case (_, 11...14): form = many
    case (1, _): form = one
    case (2...4, _): form = few
    default: form = many
    }
    return "\(n) \(form)"
}

func wordCount(_ n: Int) -> String { plural(n, "слово", "слова", "слов") }
func dayCount(_ n: Int) -> String { plural(n, "день", "дня", "дней") }
