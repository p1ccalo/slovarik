import SwiftUI

struct LearnView: View {
    @EnvironmentObject private var store: ProgressStore
    @AppStorage("level") private var level: Level = .a1
    @AppStorage("batchSize") private var batchSize = 10
    @State private var session: StudySession?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Level.allCases) { item in
                        Button { level = item } label: {
                            LevelRow(level: item, learned: store.learnedCount(in: item),
                                     total: store.words(in: item).count, isSelected: item == level)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(item == level ? .isSelected : [])
                    }
                } header: {
                    Text("Уровень")
                }

                Section {
                    Stepper("Новых слов за раз: \(batchSize)", value: $batchSize, in: 5...30, step: 5)
                }
            }
            .navigationTitle("Словарик")
            .safeAreaInset(edge: .bottom) {
                let fresh = store.newWords(in: level)
                Button {
                    session = StudySession(mode: .learn, words: Array(fresh.prefix(batchSize)))
                } label: {
                    Text(fresh.isEmpty
                         ? "Уровень \(level.rawValue) пройден"
                         : "Учить \(wordCount(min(batchSize, fresh.count))) · \(level.rawValue)")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(fresh.isEmpty)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .fullScreenCover(item: $session) { StudyView(session: $0) }
        }
    }
}

private struct LevelRow: View {
    let level: Level
    let learned: Int
    let total: Int
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 14) {
            Text(level.rawValue)
                .font(.system(.title2, design: .serif, weight: .semibold))
                .foregroundStyle(isSelected ? Color.brand : .primary)
                .frame(minWidth: 40, alignment: .leading)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(level.title)
                    Spacer()
                    Text("\(learned) из \(total)")
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                ProgressView(value: Double(learned), total: Double(max(total, 1)))
                    .tint(.brand)
            }
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(isSelected ? AnyShapeStyle(Color.brand) : AnyShapeStyle(.tertiary))
        }
        .padding(.vertical, 6)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
