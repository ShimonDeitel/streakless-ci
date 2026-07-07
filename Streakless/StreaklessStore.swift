import Foundation

@MainActor
final class StreaklessStore: ObservableObject {
    @Published private(set) var records: [DayRecord] = []

    /// Free plan: only the last 14 days of heatmap history are visible;
    /// Pro unlocks the full history.
    static let freeHistoryDays = 14

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.fileURL = dir.appendingPathComponent("streakless_records.json")
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") {
            try? FileManager.default.removeItem(at: fileURL)
        }
        load()
    }

    var currentStreak: Int {
        StreakCalculator.currentStreak(records: records)
    }

    var longestStreak: Int {
        StreakCalculator.longestStreak(records: records)
    }

    func record(for date: Date) -> DayRecord? {
        let key = DayRecord.dayKey(for: date)
        return records.first { DayRecord.dayKey(for: $0.date) == key }
    }

    /// Toggle today (or a given date) between no-spend and spend, or add a
    /// fresh record if none exists yet.
    func markDay(_ date: Date, isNoSpend: Bool) {
        let key = DayRecord.dayKey(for: date)
        if let idx = records.firstIndex(where: { DayRecord.dayKey(for: $0.date) == key }) {
            records[idx].isNoSpend = isNoSpend
        } else {
            records.append(DayRecord(date: date, isNoSpend: isNoSpend))
        }
        save()
    }

    /// Quirky feature: "Flip Today's Tile" — a single tap marks today as a
    /// no-spend day and triggers the tile-flip animation in the UI (the flip
    /// itself lives in the view; this just persists the state change).
    func flipTodayTile() {
        markDay(Date(), isNoSpend: true)
    }

    func clearDay(_ date: Date) {
        let key = DayRecord.dayKey(for: date)
        records.removeAll { DayRecord.dayKey(for: $0.date) == key }
        save()
    }

    func deleteAllData() {
        records = []
        save()
    }

    /// Recent days for the heatmap grid, respecting the free-tier history
    /// limit unless Pro is active.
    func recentDays(isPro: Bool, count: Int? = nil) -> [Date] {
        let limit = count ?? (isPro ? 84 : Self.freeHistoryDays)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<limit).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today)
        }
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var records: [DayRecord]
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            records = decoded.records
        }
    }

    private func save() {
        let snapshot = Snapshot(records: records)
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
