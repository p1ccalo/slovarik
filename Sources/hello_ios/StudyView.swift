import SwiftUI

struct StudySession: Identifiable {
    enum Mode { case learn, review, practice }

    let id = UUID()
    let mode: Mode
    let words: [Word]
}

private enum SwipeDirection {
    case left, right, up, down

    var icon: String {
        switch self {
        case .left: "arrow.left"
        case .right: "arrow.right"
        case .up: "arrow.up"
        case .down: "arrow.down"
        }
    }

    /// Куда улетает карточка: заведомо за край экрана.
    var exit: CGSize {
        switch self {
        case .left: CGSize(width: -700, height: 0)
        case .right: CGSize(width: 700, height: 0)
        case .up: CGSize(width: 0, height: -1100)
        case .down: CGSize(width: 0, height: 1100)
        }
    }

    init(_ t: CGSize) {
        if abs(t.width) > abs(t.height) {
            self = t.width < 0 ? .left : .right
        } else {
            self = t.height < 0 ? .up : .down
        }
    }
}

private struct Answer {
    let title: String
    let hint: String
    let color: Color
    let direction: SwipeDirection
    let perform: () -> Void
}

/// Всё, что нужно, чтобы вернуться к предыдущей карточке.
private struct UndoStep {
    let word: Word
    let state: CardState?
    let queue: [Word]
    let recalledOnce: Set<String>
    let missed: Set<String>
    let direction: SwipeDirection
    let date: Date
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
    @State private var history: [UndoStep] = []
    @State private var offset: CGSize = .zero
    /// Карточка летит: новые ответы не принимаем.
    @State private var isFlying = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let swipeThreshold: CGFloat = 100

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
                Button { undo() } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.headline)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .disabled(history.isEmpty)
                .accessibilityLabel("Вернуться к предыдущему слову")
                ProgressView(value: Double(doneCount), total: Double(max(session.words.count, 1)))
                Text("\(doneCount)/\(session.words.count)")
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .disabled(isFlying)

            if let word = queue.first {
                deck(word)
                    .zIndex(1)
                controls(word)
                    .frame(minHeight: 56)
                    .disabled(isFlying)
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

    /// Верхняя карточка и следующая под ней.
    private func deck(_ word: Word) -> some View {
        let distance = max(abs(offset.width), abs(offset.height))
        let progress = min(distance / Self.swipeThreshold, 1)
        return ZStack {
            if queue.count > 1 {
                card(queue[1], revealed: false)
                    .scaleEffect(0.94 + 0.06 * progress)
                    .opacity(progress)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            card(word, revealed: revealed)
                .overlay(alignment: .top) { swipeLabel(word, progress: progress) }
                .shadow(color: .black.opacity(0.12 * progress), radius: 12)
                .rotationEffect(.degrees(offset.width / 28))
                .offset(offset)
                .onTapGesture { reveal() }
                .gesture(swipe(word))
        }
    }

    @ViewBuilder
    private func swipeLabel(_ word: Word, progress: CGFloat) -> some View {
        if offset != .zero, let answer = answer(for: SwipeDirection(offset), word) {
            Label(answer.title, systemImage: answer.direction.icon)
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(answer.color, in: .capsule)
                .padding(.top, 72)
                .opacity(progress)
                .accessibilityHidden(true)
        }
    }

    private func swipe(_ word: Word) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                if !isFlying { offset = value.translation }
            }
            .onEnded { value in
                guard !isFlying else { return }
                let t = value.translation
                let p = value.predictedEndTranslation
                let direction = SwipeDirection(t)
                let far = max(abs(t.width), abs(t.height)) > Self.swipeThreshold
                // Короткий, но резкий взмах в ту же сторону тоже считается.
                let flick = SwipeDirection(p) == direction && max(abs(p.width), abs(p.height)) > 260
                if far || flick, let answer = answer(for: direction, word) {
                    fly(word, answer, to: direction)
                } else {
                    withAnimation(.spring(duration: 0.3)) { offset = .zero }
                }
            }
    }

    private func card(_ word: Word, revealed: Bool) -> some View {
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
    }

    // MARK: Ответы

    private func answers(_ word: Word) -> [Answer] {
        let forgot = Answer(title: "Забыл", hint: "ещё раз", color: .red, direction: .left) {
            store.review(word, grade: .again)
            postpone(word)
        }
        switch session.mode {
        case .learn:
            return [
                Answer(title: "Не помню", hint: "ещё раз", color: .red, direction: .left) {
                    store.logAnswer()
                    postpone(word)
                },
                Answer(title: "Помню", hint: recalledOnce.contains(word.id) ? "завтра" : "закрепить",
                       color: .brand, direction: .down) { recall(word) },
                Answer(title: "Уже знаю", hint: "4 дня", color: .blue, direction: .right) {
                    store.learn(word, alreadyKnown: true)
                    finish()
                },
            ]
        case .review:
            return [
                forgot,
                Answer(title: "Трудно", hint: interval(word, .hard), color: .orange, direction: .up) {
                    grade(word, .hard)
                },
                Answer(title: "Хорошо", hint: interval(word, .good), color: .brand, direction: .down) {
                    grade(word, .good)
                },
                Answer(title: "Легко", hint: interval(word, .easy), color: .blue, direction: .right) {
                    grade(word, .easy)
                },
            ]
        case .practice:
            return [
                forgot,
                Answer(title: "Помню", hint: "дальше", color: .brand, direction: .right) {
                    store.logAnswer()
                    finish()
                },
            ]
        }
    }

    private func answer(for direction: SwipeDirection, _ word: Word) -> Answer? {
        let all = answers(word)
        // В тренировке ответа два, поэтому «Помню» работает и вниз, и вправо.
        if session.mode == .practice && direction == .down { return all.last }
        return all.first { $0.direction == direction }
    }

    @ViewBuilder
    private func controls(_ word: Word) -> some View {
        if !revealed {
            Button("Показать перевод") { reveal() }
                .buttonStyle(PrimaryButtonStyle())
        } else {
            HStack(spacing: 8) {
                ForEach(answers(word), id: \.title) { answer in
                    answerButton(answer) { fly(word, answer, to: answer.direction) }
                }
            }
        }
    }

    private func answerButton(_ answer: Answer, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(answer.title).font(.subheadline.weight(.semibold))
                HStack(spacing: 3) {
                    Image(systemName: answer.direction.icon).accessibilityHidden(true)
                    Text(answer.hint)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .foregroundStyle(answer.color)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(answer.color.opacity(0.13), in: .rect(cornerRadius: 14))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    /// Карточка улетает, и только потом ответ засчитывается.
    private func fly(_ word: Word, _ answer: Answer, to direction: SwipeDirection) {
        guard !isFlying else { return }
        let commit = {
            history.append(UndoStep(word: word, state: store.state(of: word), queue: queue,
                                    recalledOnce: recalledOnce, missed: missed,
                                    direction: direction, date: Date()))
            answer.perform()
            offset = .zero
            isFlying = false
        }
        if reduceMotion {
            commit()
            return
        }
        isFlying = true
        withAnimation(.easeIn(duration: 0.25)) {
            offset = direction.exit
        } completion: {
            commit()
        }
    }

    /// Карточка прилетает обратно с той стороны, куда улетела.
    private func undo() {
        guard !isFlying, let step = history.popLast() else { return }
        store.undoAnswer(step.word, restoring: step.state, answeredAt: step.date)
        queue = step.queue
        recalledOnce = step.recalledOnce
        missed = step.missed
        revealed = true
        guard !reduceMotion else { return }
        isFlying = true
        offset = step.direction.exit
        // Следующий кадр: сначала карточка должна оказаться за экраном.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(30))
            withAnimation(.easeOut(duration: 0.3)) {
                offset = .zero
            } completion: {
                isFlying = false
            }
        }
    }

    private func interval(_ word: Word, _ grade: Grade) -> String {
        guard let state = store.state(of: word) else { return "" }
        return dayCount(Scheduler.next(state, grade: grade, now: store.now).interval)
    }

    private func reveal() {
        guard !revealed, !isFlying else { return }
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

    private func postpone(_ word: Word) {
        missed.insert(word.id)
        recalledOnce.remove(word.id)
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
