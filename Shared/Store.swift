import Foundation
import SwiftUI
import WidgetKit

struct Habit: Codable, Identifiable { var id = UUID(); var name: String; var color: Int }
struct TaskItem: Codable, Identifiable { var id = UUID(); var name: String; var done = false; var day: String }
struct StateData: Codable {
    var habits = [Habit(name: "Coding", color: 0), Habit(name: "Research", color: 1), Habit(name: "Sleep", color: 2), Habit(name: "Exercise", color: 3), Habit(name: "Reading", color: 4)]
    var marks: Set<String> = []
    var tasks: [TaskItem] = []
    var week = 0
}
enum Store {
    static let group = "YOUR_TEAM_ID.com.example.DayDots"
    static let colors: [Color] = [.orange, .purple, .cyan, .yellow, .green, .pink]
    static var calendar: Calendar { var c = Calendar.current; c.firstWeekday = 2; return c }
    static func day(_ date: Date = Date()) -> String { let c = calendar.dateComponents([.year,.month,.day], from: date); return String(format: "%04d-%02d-%02d", c.year ?? 0,c.month ?? 0,c.day ?? 0) }
    static func dates(_ offset: Int, now: Date = Date()) -> [Date] { let c = calendar; let start = c.dateInterval(of: .weekOfYear, for: now)!.start; return (0..<7).map { c.date(byAdding: .day, value: offset*7+$0, to: start)! } }
    static func key(_ id: UUID, _ date: Date) -> String { id.uuidString + ":" + day(date) }
    static func initial() -> StateData { var s = StateData(); for i in s.habits.indices { s.habits[i].id = UUID(uuidString: String(format: "00000000-0000-4000-8000-%012d", i+1))! }; return s }
    static func storageURL() throws -> URL {
        guard let container = FileManager.default
            .containerURL(
                forSecurityApplicationGroupIdentifier: group
            ) else {
            throw CocoaError(.fileNoSuchFile)
        }

        return container.appendingPathComponent("state.json")
    }

    static func load() -> StateData {
        do {
            let url = try storageURL()

            guard FileManager.default.fileExists(
                atPath: url.path
            ) else {
                return initial()
            }

            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(
                StateData.self, from: data
            )
        } catch {
            print("DayDots READ ERROR: \(error)")
            return initial()
        }
    }

    static func change(
        _ edit: (inout StateData) -> Void
    ) {
        do {
            let url = try storageURL()
            var s = load()
            edit(&s)

            let data = try JSONEncoder().encode(s)
            try data.write(to: url, options: .atomic)

            print("DayDots SAVE SUCCESS: \(url.path)")

            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            print("DayDots SAVE ERROR: \(error)")
        }
    }
}
