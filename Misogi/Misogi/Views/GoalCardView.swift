import SwiftUI

struct GoalCardView: View {
    let goal: Goal
    let onToggleComplete: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteConfirmation = false
    @State private var animateCheck = false

    var body: some View {
        VStack(spacing: 0) {
            // Main content
            VStack(spacing: 16) {
                statusBadge

                Text(goal.title)
                    .font(.title2.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)

                if !goal.notes.isEmpty {
                    Text(goal.notes)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(24)

            Divider()

            // Action buttons
            HStack(spacing: 0) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        animateCheck = true
                        onToggleComplete()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        animateCheck = false
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: goal.isCompleted ? "arrow.uturn.backward.circle" : "checkmark.circle.fill")
                            .scaleEffect(animateCheck ? 1.3 : 1.0)

                        Text(goal.isCompleted ? "Undo" : "Complete")
                            .font(.subheadline.weight(.medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(goal.isCompleted ? .secondary : .green)
                }

                Divider()
                    .frame(height: 20)

                Button {
                    showDeleteConfirmation = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "trash")
                        Text("Remove")
                            .font(.subheadline.weight(.medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(.red.opacity(0.8))
                }
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemGroupedBackground))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(
                    goal.isCompleted ? Color.green.opacity(0.3) : Color.clear,
                    lineWidth: 2
                )
        }
        .confirmationDialog(
            "Remove today's goal?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Remove", role: .destructive) {
                withAnimation {
                    onDelete()
                }
            }
        } message: {
            Text("This will remove your goal for today. You can set a new one afterward.")
        }
    }

    private var statusBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: goal.isCompleted ? "checkmark.seal.fill" : "circle.dotted")
                .font(.caption)

            Text(goal.isCompleted ? "Completed" : "In Progress")
                .font(.caption.weight(.semibold))
                .textCase(.uppercase)
                .tracking(0.8)
        }
        .foregroundStyle(goal.isCompleted ? .green : .orange)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background {
            Capsule()
                .fill(goal.isCompleted ? Color.green.opacity(0.1) : Color.orange.opacity(0.1))
        }
    }
}

#Preview("In Progress") {
    GoalCardView(
        goal: Goal(title: "Run 5 kilometers without stopping", notes: "Start at the park, maintain steady pace"),
        onToggleComplete: {},
        onDelete: {}
    )
    .padding()
}

#Preview("Completed") {
    GoalCardView(
        goal: {
            let g = Goal(title: "Read 50 pages of Deep Work")
            g.markCompleted()
            return g
        }(),
        onToggleComplete: {},
        onDelete: {}
    )
    .padding()
}
