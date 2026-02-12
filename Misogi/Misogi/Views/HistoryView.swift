import SwiftUI
import SwiftData

struct HistoryView: View {
    @Bindable var viewModel: GoalViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.pastGoals.isEmpty {
                    emptyState
                } else {
                    goalList
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("History")
            .onAppear {
                viewModel.fetchPastGoals()
            }
        }
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.clock")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)

            Text("No past goals yet")
                .font(.title3.weight(.medium))

            Text("Your completed goals will appear here.\nStart by setting today's goal.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    // MARK: - List

    private var goalList: some View {
        List {
            ForEach(groupedByMonth, id: \.key) { month, goals in
                Section {
                    ForEach(goals, id: \.id) { goal in
                        HistoryRow(goal: goal)
                    }
                } header: {
                    Text(month)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .textCase(nil)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Grouping

    private var groupedByMonth: [(key: String, value: [Goal])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"

        let grouped = Dictionary(grouping: viewModel.pastGoals) { goal in
            formatter.string(from: goal.date)
        }

        return grouped
            .sorted { lhs, rhs in
                guard let lDate = lhs.value.first?.date,
                      let rDate = rhs.value.first?.date else { return false }
                return lDate > rDate
            }
    }
}

// MARK: - HistoryRow

private struct HistoryRow: View {
    let goal: Goal

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: goal.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(goal.isCompleted ? .green : .secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text(goal.title)
                    .font(.body.weight(.medium))
                    .strikethrough(goal.isCompleted, color: .secondary)

                Text(dayString(for: goal.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func dayString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: date)
    }
}

#Preview {
    HistoryView(viewModel: GoalViewModel(modelContext: try! ModelContainer(for: Goal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)).mainContext))
}
