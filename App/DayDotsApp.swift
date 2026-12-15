import SwiftUI
import AppKit
import WidgetKit
@main struct DayDotsApp: App {
    var body: some Scene { WindowGroup { Manager() }.defaultSize(width: 520, height: 550) }
}
struct Manager: View {
    @State private var data = Store.load()
    @State private var habit = ""
    @State private var task = ""
    @State private var color = 0
    func edit(_ action: (inout StateData) -> Void) { Store.change(action); data = Store.load() }
    var body: some View {
        Form {
            Section("习惯 · Habits（最多 5 项）") {
                ForEach(data.habits) { h in
                    HStack {
                        Circle().fill(Store.colors[h.color % Store.colors.count]).frame(width: 14,height: 14)
                        TextField("Name", text: Binding(get: { data.habits.first(where: {$0.id == h.id})?.name ?? "" }, set: { v in edit { s in if let i = s.habits.firstIndex(where: {$0.id == h.id}) { s.habits[i].name = v } } }))
                        Picker("Color", selection: Binding(get: { data.habits.first(where: {$0.id == h.id})?.color ?? 0 }, set: { v in edit { s in if let i = s.habits.firstIndex(where: {$0.id == h.id}) { s.habits[i].color = v } } })) { ForEach(0..<Store.colors.count,id: \.self) { i in Text(["Orange","Purple","Blue","Yellow","Green","Pink"][i]).tag(i) } }.labelsHidden().frame(width: 100)
                        Button { edit { $0.habits.removeAll { $0.id == h.id } } } label: { Image(systemName: "trash") }
                    }
                }
                HStack { TextField("New habit", text: $habit); Button("Add") { let n = habit.trimmingCharacters(in: .whitespacesAndNewlines); guard !n.isEmpty else { return }; edit { if $0.habits.count < 5 { $0.habits.append(Habit(name:n,color:color)); } }; habit = ""; color = (color+1)%6 }.disabled(data.habits.count >= 5 || habit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
            }
            Section("今日待办 · Today") {
                ForEach(data.tasks.filter { $0.day == Store.day() }) { t in
                    HStack { Button { edit { s in if let i = s.tasks.firstIndex(where: {$0.id == t.id}) { s.tasks[i].done.toggle() } } } label: { Image(systemName:t.done ? "checkmark.circle.fill":"circle") }.buttonStyle(.plain); Text(t.name).strikethrough(t.done); Spacer(); Button { edit { $0.tasks.removeAll { $0.id == t.id } } } label: { Image(systemName:"trash") } }
                }
                HStack { TextField("New task", text:$task).onSubmit(addTask); Button("Add",action:addTask) }
                Button("Bring forward unfinished tasks") { edit { s in for i in s.tasks.indices where !s.tasks[i].done && s.tasks[i].day < Store.day() { s.tasks[i].day = Store.day() } } }
            }
            Button("Refresh") {
                data = Store.load()
                WidgetCenter.shared.reloadAllTimelines()
            }
            Text("Add DayDots widgets from Edit Widgets on your desktop.").foregroundStyle(.secondary)
        }.formStyle(.grouped).padding().onReceive(NotificationCenter.default.publisher(for:NSApplication.didBecomeActiveNotification)) { _ in data = Store.load() }
    }
    func addTask() { let n = task.trimmingCharacters(in:.whitespacesAndNewlines); guard !n.isEmpty else { return }; edit { $0.tasks.append(TaskItem(name:n,day:Store.day())) }; task = "" }
}
