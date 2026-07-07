import Foundation

/// Whether a given calendar day was a "no-spend day" (deliberately did not
/// spend money) or a spend day. Tracked manually — no bank linkage.
struct DayRecord: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var date: Date
    var isNoSpend: Bool

    static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter.string(from: date)
    }
}

/// Computes streak and heatmap data from a set of DayRecords.
enum StreakCalculator {
    static func currentStreak(records: [DayRecord], asOf referenceDate: Date = Date()) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var cursor = calendar.startOfDay(for: referenceDate)
        let byKey = Dictionary(uniqueKeysWithValues: records.map { (DayRecord.dayKey(for: $0.date), $0) })

        while true {
            let key = DayRecord.dayKey(for: cursor)
            guard let record = byKey[key], record.isNoSpend else { break }
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    static func longestStreak(records: [DayRecord]) -> Int {
        let sorted = records.filter { $0.isNoSpend }.map { Calendar.current.startOfDay(for: $0.date) }.sorted()
        guard !sorted.isEmpty else { return 0 }
        var longest = 1
        var current = 1
        for i in 1..<sorted.count {
            let diff = Calendar.current.dateComponents([.day], from: sorted[i - 1], to: sorted[i]).day ?? 0
            if diff == 1 {
                current += 1
            } else if diff > 1 {
                current = 1
            }
            longest = max(longest, current)
        }
        return longest
    }
}
