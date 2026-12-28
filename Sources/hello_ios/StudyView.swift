import SwiftUI

struct StudySession: Identifiable {
    enum Mode { case learn, review, practice }

    let id = UUID()
    let mode: Mode
    let words: [Word]
}

struct StudyView: View {
    let session: StudySession

    @EnvironmentObject private var store: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var queue: [Word]
    @State private var revealed = false
    /// Новые слова, которые уже вспомнили один раз: нужен второй.
    @State private var recalledOnce: Set<String> = []
    @State private var missed: Set<String> = []

    init(session: StudySession) {
        self.session = session
        _queue = State(initialValue: session.words)
    }

    private var doneCount: Int { session.words.count - queue.count }

    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Закрыть")
                ProgressView(value: Double(doneCount), total: Double(max(session.words.count, 1)))
                Text("\(doneCount)/\(session.words.count)")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }

            if let word = queue.first {
                card(word)
                controls(word)
            } else {
                summary
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .background(Color(uiColor: .systemGroupedBackground))
        .tint(.brand)
    }

    // MARK: Карточка

    private func card(_ word: Word) -> some View {
        VStack(spacing: 18) {
            HStack {
                Text(word.level.rawValue)
                if session.mode == .learn && !recalledOnce.contains(word.id) && !missed.contains(word.id) {
                    Text("новое слово")
                }
                Spacer()
                SpeakButton(text: word.english)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            Spacer(minLength: 0)
            Text(word.english)
                .font(.system(size: 42, weight: .semibold, design: .serif))
                .minimumScaleFactor(0.5)
                .lineLimit(2)
            if revealed {
                Text(word.russian)
                    .font(.title2)
                    .foregroundStyle(Color.brand)
                Divider()
                HStack(alignment: .center) {
                    Text(word.example)
                        .font(.system(.body, design: .serif))
                        .italic()
                        .foregroundStyle(.secondary)
                    SpeakButton(text: word.example)
                }
            } else {
                Text("Вспомните перевод")
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .multilineTextAlignment(.center)
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
        .contentShape(.rect)
        .onTapGesture { reveal() }
    }

    // MARK: Ответы

    @ViewBuilder
    private func controls(_ word: Word) -> some View {
        if !revealed {
            Button("Показать перевод") { reveal() }
                .buttonStyle(PrimaryButtonStyle())
        } else {
            HStack(spacing: 8) {
                switch session.mode {
                case .learn:
                    answer("Не помню", "ещё раз", .red) { postpone(word) }
                    answer("Помню", recalledOnce.contains(word.id) ? "завтра" : "закрепить", .brand) { recall(word) }
                    answer("Уже знаю", "4 дня", .blue) {
                        store.learn(word, alreadyKnown: true)
                        finish()
                    }
                case .review:
                    answer("Забыл", "ещё раз", .red) {
                        store.review(word, grade: .again)
                        postpone(word, log: false)
                    }
                    answer("Трудно", interval(word, .hard), .orange) { grade(word, .hard) }
                    answer("Хорошо", interval(word, .good), .brand) { grade(word, .good) }
                    answer("Легко", interval(word, .easy), .blue) { grade(word, .easy) }
                case .practice:
                    answer("Забыл", "ещё раз", .red) {
                        store.review(word, grade: .again)
                        postpone(word, log: false)
                    }
                    answer("Помню", "дальше", .brand) {
                        store.logAnswer()
                        finish()
                    }
                }
            }
        }
    }

    private func answer(_ title: String, _ hint: String, _ color: Color,
                        action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(hint).font(.caption).foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(color.opacity(0.13), in: .rect(cornerRadius: 14))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func interval(_ word: Word, _ grade: Grade) -> String {
        guard let state = store.state(of: word) else { return "" }
        return dayCount(Scheduler.next(state, grade: grade, now: store.now).interval)
    }

    private func reveal() {
        guard !revealed else { return }
        withAnimation(.easeOut(duration: 0.2)) { revealed = true }
    }

    private func recall(_ word: Word) {
        if recalledOnce.contains(word.id) {
            store.learn(word, alreadyKnown: false)
            finish()
        } else {
            recalledOnce.insert(word.id)
            store.logAnswer()
            requeue(after: 5)
        }
    }

    private func postpone(_ word: Word, log: Bool = true) {
        missed.insert(word.id)
        recalledOnce.remove(word.id)
        if log { store.logAnswer() }
        requeue(after: 3)
    }

    private func grade(_ word: Word, _ grade: Grade) {
        store.review(word, grade: grade)
        finish()
    }

    private func requeue(after distance: Int) {
        let word = queue.removeFirst()
        queue.insert(word, at: min(distance, queue.count))
        revealed = false
    }

    private func finish() {
        queue.removeFirst()
        revealed = false
    }

    // MARK: Итог

    private var summary: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Color.brand)
            Text(session.mode == .learn
                 ? "Выучено: \(wordCount(session.words.count))"
                 : "Повторено: \(wordCount(session.words.count))")
                .font(.title2.bold())
            Text(missed.isEmpty
                 ? "Без единой ошибки"
                 : "Дались не сразу: \(wordCount(missed.count))")
                .foregroundStyle(.secondary)
            Spacer()
            Button("Готово") { dismiss() }
                .buttonStyle(PrimaryButtonStyle())
        }
    }
}
