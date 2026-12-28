import SwiftUI

struct ReviewView: View {
    @EnvironmentObject private var store: ProgressStore
    @State private var session: StudySession?
    @State private var search = ""
    @State private var filter: Level?

    private var visible: [Word] {
        store.learned.filter { word in
            (filter == nil || word.level == filter)
                && (search.isEmpty
                    || word.english.localizedCaseInsensitiveContains(search)
                    || word.russian.localizedCaseInsensitiveContains(search))
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.learned.isEmpty {
                    ContentUnavailableView(
                        "Пока нечего повторять",
                        systemImage: "rectangle.stack",
                        description: Text("Выучите первые слова на вкладке «Учить», и они появятся здесь."))
                } else {
                    list
                }
            }
            .navigationTitle("Повторение")
            .fullScreenCover(item: $session) { StudyView(session: $0) }
        }
    }

    private var list: some View {
        List {
            Section {
                let due = store.due
                VStack(alignment: .leading, spacing: 14) {
                    if due.isEmpty {
                        Text("На сегодня всё повторено")
                            .font(.headline)
                        if let next = store.nextDue {
                            Text("Следующее повторение: \(next.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "ru_RU"))))")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("Пора повторить \(wordCount(due.count))")
                            .font(.headline)
                        Button("Начать") {
                            session = StudySession(mode: .review, words: due)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                }
                .padding(.vertical, 6)
            }

            Section {
                Picker("Уровень", selection: $filter) {
                    Text("Все уровни").tag(Level?.none)
                    ForEach(Level.allCases) { Text($0.rawValue).tag(Level?.some($0)) }
                }
                Button("Прогнать до 20 слов вперемешку") {
                    session = StudySession(mode: .practice, words: Array(visible.shuffled().prefix(20)))
                }
                .disabled(visible.isEmpty)
            } footer: {
                Text("Свободная тренировка. Срок повторения сдвинется только у забытых слов.")
            }

            Section("Выученные слова: \(visible.count)") {
                ForEach(visible) { word in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(word.english)
                                .font(.system(.body, design: .serif, weight: .semibold))
                            Text(word.russian)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if store.state(of: word)?.isMastered == true {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(Color.brand)
                                .accessibilityLabel("Закреплено")
                        }
                        SpeakButton(text: word.english)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: "Найти слово")
    }
}
