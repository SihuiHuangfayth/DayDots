import SwiftUI
import WidgetKit
import AppIntents
struct MarkIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle habit"
    @Parameter(title:"Mark key") var key: String
    init() {}
    init(_ key: String) { self.key = key }
    func perform() async throws -> some IntentResult { Store.change { if $0.marks.contains(key) { $0.marks.remove(key) } else { $0.marks.insert(key) } }; return .result() }
}
struct WeekIntent: AppIntent {
    static var title: LocalizedStringResource = "Change week"
    @Parameter(title:"Offset") var offset: Int
    init() {}
    init(_ offset: Int) { self.offset = offset }
    func perform() async throws -> some IntentResult { Store.change { $0.week = offset }; return .result() }
}
struct TaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle task"
    @Parameter(title:"Task ID") var id: String
    init() {}
    init(_ id: UUID) { self.id = id.uuidString }
    func perform() async throws -> some IntentResult { Store.change { s in if let i = s.tasks.firstIndex(where: {$0.id.uuidString == id}) { s.tasks[i].done.toggle() } }; return .result() }
}
struct Entry: TimelineEntry { let date: Date; let data: StateData }
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry(date:Date(),data:StateData()) }
    func getSnapshot(in context: Context, completion: @escaping (Entry)->Void) { completion(Entry(date:Date(),data:Store.load())) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>)->Void) { let now = Date(); let next = Store.calendar.date(byAdding:.day,value:1,to:Store.calendar.startOfDay(for:now))!; completion(Timeline(entries:[Entry(date:now,data:Store.load())],policy:.after(next))) }
}
struct HabitsView: View {
    let entry: Entry
    var body: some View {
        let s = entry.data; let dates = Store.dates(s.week,now:entry.date)
        VStack(spacing: 4) {
            HStack(spacing: 12) {
                Text("\(s.week == 0 ? "本周" : "周") · \(dates[0].formatted(.dateTime.month(.defaultDigits).day())) – \(dates[6].formatted(.dateTime.month(.defaultDigits).day()))").font(.system(size:12,weight:.bold)).lineLimit(1)
                Spacer(minLength:0)
                Button(intent:WeekIntent(s.week-1)) { Image(systemName:"chevron.left") }.buttonStyle(.plain)
                Button(intent:WeekIntent(s.week+1)) { Image(systemName:"chevron.right") }.buttonStyle(.plain)
                Button(intent:WeekIntent(0)) { Text("今天").font(.system(size:12,weight:.semibold)) }.buttonStyle(.plain)
            }
            Spacer(minLength:0)
            HStack(spacing:3) { Color.clear.frame(width:64,height:12); ForEach(0..<7,id:\.self) { i in Text(["Mon","Tue","Wed","Thu","Fri","Sat","Sun"][i]).font(.system(size:9,weight:.semibold)).frame(maxWidth:.infinity).background(Store.day(dates[i]) == Store.day(entry.date) ? Color.white.opacity(0.18) : .clear,in:RoundedRectangle(cornerRadius:4)) } }
            ForEach(s.habits.prefix(5)) { h in
                HStack(spacing:3) { Text(h.name).font(.system(size:11,weight:.medium)).lineLimit(1).frame(width:64,alignment:.leading)
                    ForEach(dates,id:\.self) { d in let key = Store.key(h.id,d); let done = s.marks.contains(key)
                        Button(intent:MarkIntent(key)) { Circle().fill(done ? Store.colors[h.color % Store.colors.count] : .clear).overlay(Circle().strokeBorder(done ? .clear : Color.white.opacity(0.35),lineWidth:1)).frame(width:15,height:15).frame(maxWidth:.infinity).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityLabel("\(h.name) \(Store.day(d))")
                    }
                }
            }
            Spacer(minLength:0)
        }.foregroundStyle(.white).containerBackground(for:.widget) { Color(red:0.12,green:0.15,blue:0.19) }
    }
}
struct TasksView: View {
    let entry: Entry
    @Environment(\.widgetFamily) var family
    var body: some View {
        let tasks = entry.data.tasks.filter { $0.day == Store.day(entry.date) }; let limit = family == .systemSmall ? 4 : 5
        VStack(alignment:.leading,spacing:6) {
            HStack { Text("今日待办").font(.system(size:15,weight:.bold)); Spacer(); Link(destination:URL(string:"daydots://tasks")!) { Image(systemName:"plus") } }
            if tasks.isEmpty {
                Text("No tasks yet")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ForEach(tasks.prefix(limit)) { t in Button(intent:TaskIntent(t.id)) { HStack(spacing:6) { Image(systemName:t.done ? "checkmark":"circle.fill").font(.system(size: t.done ? 11 : 6)); Text(t.name).font(.system(size:11)).strikethrough(t.done).lineLimit(1); Spacer(minLength:0) }.contentShape(Rectangle()) }.buttonStyle(.plain).opacity(t.done ? 0.6 : 1) }
            Spacer(minLength:0)
            if tasks.count > limit { Text("+\(tasks.count-limit) more · Open app").font(.system(size:9)) }
        }.foregroundStyle(.white).containerBackground(for:.widget) { Color(red:0.12,green:0.15,blue:0.19) }.widgetURL(URL(string:"daydots://tasks"))
    }
}
struct HabitsWidget: Widget { var body: some WidgetConfiguration { StaticConfiguration(kind:"DayDotsHabits",provider:Provider()) { HabitsView(entry:$0) }.configurationDisplayName("Weekly Habits").description("Track your habits every week.").supportedFamilies([.systemMedium]) } }
struct TasksWidget: Widget { var body: some WidgetConfiguration { StaticConfiguration(kind:"DayDotsTasks",provider:Provider()) { TasksView(entry:$0) }.configurationDisplayName("Today’s Tasks").description("Your daily to-do list.").supportedFamilies([.systemSmall,.systemMedium]) } }
@main struct DayDotsBundle: WidgetBundle { var body: some Widget { HabitsWidget(); TasksWidget() } }
