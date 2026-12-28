import SwiftUI

@main
struct hello_iosApp: App {
    @StateObject private var store = ProgressStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(.brand)
        }
        .onChange(of: scenePhase) { _, phase in
            // Приложение могло пролежать открытым до следующего дня.
            if phase == .active { store.refreshDate() }
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var store: ProgressStore

    var body: some View {
        TabView {
            LearnView()
                .tabItem { Label("Учить", systemImage: "book") }
            ReviewView()
                .tabItem { Label("Повторение", systemImage: "arrow.triangle.2.circlepath") }
                .badge(store.due.count)
            StatsView()
                .tabItem { Label("Прогресс", systemImage: "chart.bar") }
        }
        .alert("Прогресс", isPresented: Binding(
            get: { store.saveError != nil },
            set: { if !$0 { store.dismissError() } }
        )) {
            Button("Понятно") {}
        } message: {
            Text(store.saveError ?? "")
        }
    }
}
