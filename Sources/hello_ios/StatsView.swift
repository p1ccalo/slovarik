import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: ProgressStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    row("Выучено", wordCount(store.learned.count))
                    row("Закреплено надолго", wordCount(store.masteredCount))
                    row("Занятия подряд", dayCount(store.streak))
                } footer: {
                    Text("Слово закреплено, когда перерыв между повторениями дорос до трёх недель.")
                }
                Section("Ответы за неделю") {
                    WeekChart(days: week)
                        .padding(.vertical, 8)
                }
                Section("По уровням") {
                    ForEach(Level.allCases) { level in
                        row("\(level.rawValue) · \(level.title)",
                            "\(store.learnedCount(in: level)) из \(store.words(in: level).count)")
                    }
                }
            }
            .navigationTitle("Прогресс")
        }
    }

    private var week: [(date: Date, count: Int)] {
        (0..<7).reversed().compactMap { offset in
            Calendar.current.date(byAdding: .day, value: -offset, to: store.now)
                .map { ($0, store.answers(on: $0)) }
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        LabeledContent(title) {
            Text(value).monospacedDigit().fontWeight(.semibold).foregroundStyle(.primary)
        }
    }
}

private struct WeekChart: View {
    let days: [(date: Date, count: Int)]

    var body: some View {
        let peak = max(days.map(\.count).max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(days, id: \.date) { day in
                VStack(spacing: 6) {
                    Text(day.count > 0 ? "\(day.count)" : " ")
                        .font(.caption2)
                        .monospacedDigit()
                    RoundedRectangle(cornerRadius: 4)
                        .fill(day.count > 0 ? AnyShapeStyle(Color.brand) : AnyShapeStyle(.quaternary))
                        .frame(height: day.count > 0 ? max(6, 90 * Double(day.count) / Double(peak)) : 3)
                    Text(day.date.formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier: "ru_RU"))))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(height: 135, alignment: .bottom)
    }
}
