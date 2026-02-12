import SwiftUI

struct TodayView: View {
    @Bindable var viewModel: GoalViewModel
    @State private var showingSetGoal = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    headerSection
                    goalSection
                    statsSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Misogi")
            .toolbar {
                if viewModel.hasTodayGoal {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingSetGoal = true
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title3)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingSetGoal) {
                viewModel.refresh()
            } content: {
                SetGoalView(viewModel: viewModel)
            }
            .onAppear {
                viewModel.refresh()
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text(dateString)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(1.2)

            Text("One Goal")
                .font(.system(size: 34, weight: .bold, design: .serif))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    // MARK: - Goal

    private var goalSection: some View {
        Group {
            if let goal = viewModel.todayGoal {
                GoalCardView(
                    goal: goal,
                    onToggleComplete: { viewModel.toggleCompletion() },
                    onDelete: { viewModel.deleteTodayGoal() }
                )
            } else {
                emptyState
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "mountain.2.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)

            VStack(spacing: 8) {
                Text("No goal set for today")
                    .font(.title3.weight(.medium))

                Text("Misogi is the practice of choosing one\nhard thing each day and completing it.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                showingSetGoal = true
            } label: {
                Label("Set Today's Goal", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.roundedRectangle(radius: 14))
        }
        .padding(32)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Streak",
                value: "\(viewModel.completionStreak)",
                icon: "flame.fill",
                color: .orange
            )
            StatCard(
                title: "Completed",
                value: "\(viewModel.totalCompleted)",
                icon: "checkmark.circle.fill",
                color: .green
            )
            StatCard(
                title: "Total",
                value: "\(viewModel.totalGoals)",
                icon: "target",
                color: .accentColor
            )
        }
    }

    // MARK: - Helpers

    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: .now)
    }
}

// MARK: - StatCard

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.title.bold())
                .foregroundStyle(.primary)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        }
    }
}

#Preview {
    TodayView(viewModel: GoalViewModel(modelContext: try! ModelContainer(for: Goal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)).mainContext))
}
