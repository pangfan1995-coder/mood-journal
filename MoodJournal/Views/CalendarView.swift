import SwiftUI
import CoreData

struct CalendarView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \Entry.date, ascending: false)])
    private var entries: FetchedResults<Entry>

    @State private var displayedMonth = CalendarView.startOfCurrentMonth()
    @State private var selectedEntry: Entry?
    @State private var showingEditor = false
    @State private var showingSettings = false

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let weekdaySymbols = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                monthNavigationHeader
                    .padding(.horizontal)
                    .padding(.bottom, 8)

                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(weekdaySymbols, id: \.self) { symbol in
                        Text(symbol)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)

                LazyVGrid(columns: columns, spacing: 6) {
                    ForEach(Array(calendarDays.enumerated()), id: \.offset) { _, date in
                        if let date {
                            DayCell(
                                date: date,
                                hasEntry: entry(for: date) != nil,
                                isToday: calendar.isDateInToday(date)
                            )
                            .onTapGesture { tapped(date) }
                        } else {
                            Color.clear.aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top)
            .navigationTitle("Mood Journal")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Settings") { showingSettings = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingEditor = true } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showingEditor) {
                EntryEditorView(date: Date(), existingEntry: entryForToday())
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(item: $selectedEntry) { entry in
                EntryDetailView(entry: entry)
                    .environment(\.managedObjectContext, viewContext)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onAppear {
                if KeychainService.loadAPIKey() == nil {
                    showingSettings = true
                }
            }
        }
    }

    private var monthNavigationHeader: some View {
        HStack {
            Button { changeMonth(by: -1) } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 44, height: 44)
            }
            Spacer()
            Text(displayedMonth, format: .dateTime.year().month(.wide))
                .font(.title3.bold())
            Spacer()
            Button { changeMonth(by: 1) } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 44, height: 44)
            }
        }
    }

    private var calendarDays: [Date?] {
        let firstOfMonth = displayedMonth
        let range = calendar.range(of: .day, in: .month, for: firstOfMonth)!
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth) - 1

        var days: [Date?] = Array(repeating: nil, count: firstWeekday)
        for day in range {
            days.append(calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth))
        }
        while days.count % 7 != 0 { days.append(nil) }
        return days
    }

    private func entry(for date: Date) -> Entry? {
        entries.first { calendar.isDate($0.date ?? .distantPast, inSameDayAs: date) }
    }

    private func entryForToday() -> Entry? {
        entries.first { calendar.isDateInToday($0.date ?? .distantPast) }
    }

    private func tapped(_ date: Date) {
        if let existing = entry(for: date) {
            selectedEntry = existing
        } else if calendar.isDateInToday(date) {
            showingEditor = true
        }
    }

    private func changeMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) else { return }
        displayedMonth = newMonth
    }

    private static func startOfCurrentMonth() -> Date {
        let cal = Calendar.current
        return cal.date(from: cal.dateComponents([.year, .month], from: Date()))!
    }
}

struct DayCell: View {
    let date: Date
    let hasEntry: Bool
    let isToday: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(background)
            Text(date, format: .dateTime.day())
                .font(.system(size: 15))
                .foregroundStyle(isToday ? .white : .primary)
            if hasEntry && !isToday {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 5, height: 5)
                    .offset(y: 12)
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var background: Color {
        if isToday { return .accentColor }
        return .clear
    }
}
