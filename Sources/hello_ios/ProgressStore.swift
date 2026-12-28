import Foundation

/// Прогресс пользователя. Пишется на диск после каждого ответа.
@MainActor
final class ProgressStore: ObservableObject {
    private struct Snapshot: Codable {
        var cards: [String: CardState] = [:]
        /// Число ответов по дням, для серии и графика.
        var activity: [String: Int] = [:]
    }

    @Published private var data = Snapshot()
    @Published private(set) var now = Date()
    @Published private(set) var saveError: String?

    private let fileURL: URL

    init() {
        fileURL = URL.applicationSupportDirectory.appending(path: "progress.json")
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            data = try JSONDecoder().decode(Snapshot.self, from: Data(contentsOf: fileURL))
        } catch {
            // Не затираем нечитаемый файл: откладываем копию в сторону.
            let backup = fileURL.deletingLastPathComponent()
                .appending(path: "progress-\(Int(Date().timeIntervalSince1970)).bak")
            try? FileManager.default.copyItem(at: fileURL, to: backup)
            saveError = "Не удалось прочитать сохранённый прогресс."
        }
    }

    // MARK: Чтение

    func state(of word: Word) -> CardState? { data.cards[word.id] }

    var learned: [Word] { Vocabulary.all.filter { data.cards[$0.id] != nil } }

    /// Слова, которым пора повториться, самые просроченные первыми.
    var due: [Word] {
        learned
            .compactMap { word in data.cards[word.id].map { (word, $0.due) } }
            .filter { $0.1 <= now }
            .sorted { $0.1 < $1.1 }
            .map(\.0)
    }

    var nextDue: Date? { data.cards.values.map(\.due).filter { $0 > now }.min() }
    var masteredCount: Int { data.cards.values.filter(\.isMastered).count }
    var streak: Int { Streak.length(activity: data.activity, now: now) }

    func words(in level: Level) -> [Word] { Vocabulary.byLevel[level] ?? [] }
    func newWords(in level: Level) -> [Word] { words(in: level).filter { data.cards[$0.id] == nil } }
    func learnedCount(in level: Level) -> Int { words(in: level).count - newWords(in: level).count }
    func answers(on day: Date) -> Int { data.activity[Streak.key(day), default: 0] }

    // MARK: Запись

    func learn(_ word: Word, alreadyKnown: Bool) {
        now = Date()
        data.cards[word.id] = Scheduler.firstState(alreadyKnown: alreadyKnown, now: now)
        logAnswer()
    }

    func review(_ word: Word, grade: Grade) {
        guard let state = data.cards[word.id] else { return }
        now = Date()
        data.cards[word.id] = Scheduler.next(state, grade: grade, now: now)
        logAnswer()
    }

    /// Ответ, который не меняет расписание карточки.
    func logAnswer() {
        now = Date()
        data.activity[Streak.key(now), default: 0] += 1
        save()
    }

    /// Отменяет один ответ: возвращает карточку в прежнее состояние
    /// (`nil` — слово снова новое) и убирает ответ из статистики того дня.
    func undoAnswer(_ word: Word, restoring state: CardState?, answeredAt date: Date) {
        data.cards[word.id] = state
        let key = Streak.key(date)
        let count = data.activity[key, default: 0] - 1
        data.activity[key] = count > 0 ? count : nil
        now = Date()
        save()
    }

    func refreshDate() { now = Date() }
    func dismissError() { saveError = nil }

    private func save() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(data).write(to: fileURL, options: .atomic)
        } catch {
            saveError = "Не удалось сохранить прогресс: \(error.localizedDescription)"
        }
    }
}
