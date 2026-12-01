// CalendarBar — a simple menu bar calendar for macOS 13+
// Reads events from the macOS Calendar (EventKit) and shows week / month views.

import SwiftUI
import EventKit
import AppKit

// MARK: - App

@main
struct CalendarBarApp: App {
    @StateObject private var store = EventStore()

    var body: some Scene {
        MenuBarExtra {
            CalendarView()
                .environmentObject(store)
        } label: {
            Image(systemName: "calendar")
        }
        .menuBarExtraStyle(.window)   // pops up a panel instead of a menu
    }
}

// MARK: - Event store (sync with macOS Calendar)

@MainActor
final class EventStore: ObservableObject {
    let ek = EKEventStore()
    @Published var authorized = false
    @Published var denied = false
    @Published var events: [EKEvent] = []
    private var range: DateInterval?

    init() {
        // Live sync: refresh whenever Calendar data changes (iCloud, Google, Exchange, local edits)
        NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged, object: ek, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
        Task { await requestAccess() }
    }

    func requestAccess() async {
        do {
            let granted: Bool
            if #available(macOS 14.0, *) {
                granted = try await ek.requestFullAccessToEvents()
            } else {
                granted = try await ek.requestAccess(to: .event)
            }
            authorized = granted
            denied = !granted
            reload()
        } catch {
            denied = true
        }
    }

    func load(_ interval: DateInterval) {
        range = interval
        reload()
    }

    func reload() {
        guard authorized, let r = range else { return }
        let predicate = ek.predicateForEvents(withStart: r.start, end: r.end, calendars: nil)
        events = ek.events(matching: predicate).sorted {
            if $0.isAllDay != $1.isAllDay { return $0.isAllDay }
            return $0.startDate < $1.startDate
        }
    }

    func events(on day: Date) -> [EKEvent] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: day)
        let end = cal.date(byAdding: .day, value: 1, to: start)!
        return events.filter { e in
            e.startDate < end && (e.endDate > start || e.startDate >= start)
        }
    }
}

// MARK: - Main view

enum Mode: String, CaseIterable, Identifiable {
    case week = "Week", month = "Month"
    var id: String { rawValue }
}

struct CalendarView: View {
    @EnvironmentObject var store: EventStore
    @State private var mode: Mode = .week
    @State private var anchor = Date()
    private let cal = Calendar.current

    var body: some View {
        VStack(spacing: 10) {
            header
            Divider()
            if !store.authorized {
                accessView
            } else if mode == .week {
                WeekView(days: days)
            } else {
                MonthView(days: days, month: anchor)
            }
        }
        .padding(14)
        .frame(width: 920, height: 640)
        .onAppear { load() }
        .onChange(of: anchor) { _ in load() }
        .onChange(of: mode) { _ in load() }
        .onChange(of: store.authorized) { _ in load() }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 8) {
            Button { move(-1) } label: { Image(systemName: "chevron.left") }
                .keyboardShortcut(.leftArrow, modifiers: [])
            Button("Today") { anchor = Date() }
                .keyboardShortcut("t", modifiers: [])
            Button { move(1) } label: { Image(systemName: "chevron.right") }
                .keyboardShortcut(.rightArrow, modifiers: [])

            Text(title)
                .font(.title2.weight(.semibold))
                .padding(.leading, 6)

            Spacer()

            Picker("", selection: $mode) {
                ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .frame(width: 160)

            Button { store.reload() } label: { Image(systemName: "arrow.clockwise") }
                .help("Refresh")
            Button { openCalendarApp() } label: { Image(systemName: "calendar.badge.plus") }
                .help("Open Calendar app")
            Button { NSApp.terminate(nil) } label: { Image(systemName: "power") }
                .help("Quit CalendarBar")
        }
        .buttonStyle(.borderless)
    }

    private var title: String {
        if mode == .month {
            return anchor.formatted(.dateTime.month(.wide).year())
        }
        let w = cal.dateInterval(of: .weekOfYear, for: anchor)!
        let f = DateIntervalFormatter()
        f.dateTemplate = "MMMdyyyy"
        return f.string(from: w.start, to: cal.date(byAdding: .day, value: -1, to: w.end)!)
    }

    private var accessView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "calendar.badge.exclamationmark").font(.system(size: 44))
            Text(store.denied ? "Calendar access was denied." : "Waiting for Calendar access…")
                .font(.headline)
            if store.denied {
                Text("Enable CalendarBar under System Settings › Privacy & Security › Calendars (Full Access).")
                    .foregroundStyle(.secondary)
                Button("Open Privacy Settings") {
                    NSWorkspace.shared.open(URL(string:
                        "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!)
                }
                Button("Try Again") { Task { await store.requestAccess() } }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Date math

    private var interval: DateInterval {
        if mode == .week {
            return cal.dateInterval(of: .weekOfYear, for: anchor)!
        }
        let m = cal.dateInterval(of: .month, for: anchor)!
        let start = cal.dateInterval(of: .weekOfYear, for: m.start)!.start
        let lastDay = cal.date(byAdding: .day, value: -1, to: m.end)!
        let end = cal.dateInterval(of: .weekOfYear, for: lastDay)!.end
        return DateInterval(start: start, end: end)
    }

    private var days: [Date] {
        var result: [Date] = []
        var d = interval.start
        while d < interval.end {
            result.append(d)
            d = cal.date(byAdding: .day, value: 1, to: d)!
        }
        return result
    }

    private func move(_ n: Int) {
        anchor = cal.date(byAdding: mode == .week ? .weekOfYear : .month, value: n, to: anchor)!
    }

    private func load() { store.load(interval) }

    private func openCalendarApp() {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.iCal") {
            NSWorkspace.shared.openApplication(at: url, configuration: .init())
        }
    }
}

// MARK: - Week view

struct WeekView: View {
    @EnvironmentObject var store: EventStore
    let days: [Date]
    private let cal = Calendar.current

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            ForEach(days, id: \.self) { day in
                VStack(alignment: .leading, spacing: 6) {
                    DayHeader(day: day)
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            let items = store.events(on: day)
                            if items.isEmpty {
                                Text("No events").font(.caption).foregroundStyle(.tertiary)
                            }
                            ForEach(items, id: \.calendarItemIdentifier) { EventRow(event: $0, compact: false) }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(8)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(RoundedRectangle(cornerRadius: 8)
                    .fill(cal.isDateInToday(day) ? Color.accentColor.opacity(0.08) : Color.secondary.opacity(0.05)))
            }
        }
    }
}

struct DayHeader: View {
    let day: Date
    var body: some View {
        let today = Calendar.current.isDateInToday(day)
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(day.formatted(.dateTime.weekday(.abbreviated))).font(.caption).foregroundStyle(.secondary)
            Text(day.formatted(.dateTime.day()))
                .font(.title3.weight(.semibold))
                .foregroundStyle(today ? Color.white : Color.primary)
                .padding(.horizontal, 6)
                .background(Capsule().fill(today ? Color.accentColor : .clear))
        }
    }
}

// MARK: - Month view

struct MonthView: View {
    @EnvironmentObject var store: EventStore
    let days: [Date]
    let month: Date
    private let cal = Calendar.current
    private let maxPerCell = 3

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                ForEach(Array(days.prefix(7)), id: \.self) { d in
                    Text(d.formatted(.dateTime.weekday(.abbreviated)))
                        .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(0..<(days.count / 7), id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(days[(row * 7)..<(row * 7 + 7)], id: \.self) { cell($0) }
                }
            }
        }
    }

    private func cell(_ day: Date) -> some View {
        let inMonth = cal.isDate(day, equalTo: month, toGranularity: .month)
        let today = cal.isDateInToday(day)
        let items = store.events(on: day)
        return VStack(alignment: .leading, spacing: 2) {
            HStack {
                Spacer()
                Text(day.formatted(.dateTime.day()))
                    .font(.callout.weight(today ? .bold : .regular))
                    .foregroundStyle(today ? Color.white : (inMonth ? Color.primary : Color.secondary))
                    .padding(.horizontal, 5)
                    .background(Capsule().fill(today ? Color.accentColor : .clear))
            }
            ForEach(items.prefix(maxPerCell), id: \.calendarItemIdentifier) { EventRow(event: $0, compact: true) }
            if items.count > maxPerCell {
                Text("+\(items.count - maxPerCell) more").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 6)
            .fill(Color.secondary.opacity(inMonth ? 0.06 : 0.02)))
        .opacity(inMonth ? 1 : 0.6)
    }
}

// MARK: - Event row

struct EventRow: View {
    let event: EKEvent
    let compact: Bool

    var body: some View {
        let color = Color(nsColor: event.calendar?.color ?? .systemBlue)
        HStack(alignment: .top, spacing: 5) {
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 3)
            VStack(alignment: .leading, spacing: 1) {
                Text(event.title ?? "(No title)")
                    .font(compact ? .caption2 : .caption.weight(.medium))
                    .lineLimit(compact ? 1 : 2)
                if !compact {
                    Text(timeText).font(.caption2).foregroundStyle(.secondary)
                    if let loc = event.location, !loc.isEmpty {
                        Text(loc).font(.caption2).foregroundStyle(.tertiary).lineLimit(1)
                    }
                }
            }
        }
        .padding(.vertical, compact ? 1 : 3)
        .padding(.horizontal, 3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 4).fill(color.opacity(0.12)))
        .help("\(event.title ?? "")\n\(timeText)")
    }

    private var timeText: String {
        if event.isAllDay { return "All day" }
        let s = event.startDate.formatted(date: .omitted, time: .shortened)
        let e = event.endDate.formatted(date: .omitted, time: .shortened)
        return "\(s) – \(e)"
    }
}
