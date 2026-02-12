import SwiftUI

struct SetGoalView: View {
    @Bindable var viewModel: GoalViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var notes: String = ""
    @FocusState private var titleFocused: Bool

    private var isEditing: Bool {
        viewModel.todayGoal != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What's your one goal today?", text: $title, axis: .vertical)
                        .font(.headline)
                        .lineLimit(3)
                        .focused($titleFocused)
                } header: {
                    Text("Goal")
                } footer: {
                    Text("Choose something meaningful and challenging.")
                }

                Section {
                    TextField("Add any notes or context...", text: $notes, axis: .vertical)
                        .lineLimit(5)
                } header: {
                    Text("Notes")
                } footer: {
                    Text("Optional. Break it down or add motivation.")
                }

                Section {
                    Button {
                        save()
                    } label: {
                        HStack {
                            Spacer()
                            Label(
                                isEditing ? "Update Goal" : "Set Goal",
                                systemImage: isEditing ? "arrow.triangle.2.circlepath" : "mountain.2.fill"
                            )
                            .font(.headline)
                            Spacer()
                        }
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle(isEditing ? "Edit Goal" : "Set Today's Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                if let existing = viewModel.todayGoal {
                    title = existing.title
                    notes = existing.notes
                }
                titleFocused = true
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        viewModel.setTodayGoal(title: trimmedTitle, notes: notes.trimmingCharacters(in: .whitespacesAndNewlines))
        dismiss()
    }
}

#Preview {
    SetGoalView(viewModel: GoalViewModel(modelContext: try! ModelContainer(for: Goal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)).mainContext))
}
