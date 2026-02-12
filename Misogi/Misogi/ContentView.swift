import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: GoalViewModel?
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if let viewModel {
                TabView(selection: $selectedTab) {
                    TodayView(viewModel: viewModel)
                        .tabItem {
                            Label("Today", systemImage: "sun.max.fill")
                        }
                        .tag(0)

                    HistoryView(viewModel: viewModel)
                        .tabItem {
                            Label("History", systemImage: "calendar")
                        }
                        .tag(1)
                }
                .tint(.accentColor)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = GoalViewModel(modelContext: modelContext)
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Goal.self, inMemory: true)
}
