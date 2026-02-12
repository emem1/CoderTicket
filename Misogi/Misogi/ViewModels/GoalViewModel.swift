import Foundation
import SwiftData
import SwiftUI

@Observable
final class GoalViewModel {
    private var modelContext: ModelContext

    var todayGoal: Goal?
    var pastGoals: [Goal] = []
    var showingSetGoal = false

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchTodayGoal()
        fetchPastGoals()
    }

    var hasTodayGoal: Bool {
        todayGoal != nil
    }

    // MARK: - Fetching

    func fetchTodayGoal() {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!

        let predicate = #Predicate<Goal> { goal in
            goal.date >= startOfDay && goal.date < endOfDay
        }

        var descriptor = FetchDescriptor<Goal>(predicate: predicate)
        descriptor.fetchLimit = 1

        todayGoal = try? modelContext.fetch(descriptor).first
    }

    func fetchPastGoals() {
        let startOfDay = Calendar.current.startOfDay(for: .now)

        let predicate = #Predicate<Goal> { goal in
            goal.date < startOfDay
        }

        let descriptor = FetchDescriptor<Goal>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )

        pastGoals = (try? modelContext.fetch(descriptor)) ?? []
    }

    // MARK: - Actions

    func setTodayGoal(title: String, notes: String) {
        if let existing = todayGoal {
            existing.title = title
            existing.notes = notes
        } else {
            let goal = Goal(title: title, notes: notes)
            modelContext.insert(goal)
            todayGoal = goal
        }
        save()
    }

    func toggleCompletion() {
        guard let goal = todayGoal else { return }
        if goal.isCompleted {
            goal.markIncomplete()
        } else {
            goal.markCompleted()
        }
        save()
    }

    func deleteTodayGoal() {
        guard let goal = todayGoal else { return }
        modelContext.delete(goal)
        todayGoal = nil
        save()
    }

    func refresh() {
        fetchTodayGoal()
        fetchPastGoals()
    }

    // MARK: - Stats

    var completionStreak: Int {
        var streak = 0
        let calendar = Calendar.current
        var checkDate = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: .now))!

        for goal in pastGoals {
            let goalDay = calendar.startOfDay(for: goal.date)
            if goalDay == checkDate && goal.isCompleted {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else if goalDay == checkDate {
                break
            } else if goalDay < checkDate {
                break
            }
        }

        if let today = todayGoal, today.isCompleted {
            streak += 1
        }

        return streak
    }

    var totalCompleted: Int {
        let completed = pastGoals.filter(\.isCompleted).count
        let todayCompleted = (todayGoal?.isCompleted == true) ? 1 : 0
        return completed + todayCompleted
    }

    var totalGoals: Int {
        pastGoals.count + (todayGoal != nil ? 1 : 0)
    }

    // MARK: - Private

    private func save() {
        try? modelContext.save()
    }
}
