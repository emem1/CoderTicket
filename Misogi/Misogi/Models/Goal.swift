import Foundation
import SwiftData

@Model
final class Goal {
    var id: UUID
    var title: String
    var notes: String
    var date: Date
    var isCompleted: Bool
    var completedAt: Date?
    var createdAt: Date

    init(
        title: String,
        notes: String = "",
        date: Date = .now,
        isCompleted: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.date = Calendar.current.startOfDay(for: date)
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.createdAt = .now
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    func markCompleted() {
        isCompleted = true
        completedAt = .now
    }

    func markIncomplete() {
        isCompleted = false
        completedAt = nil
    }
}
