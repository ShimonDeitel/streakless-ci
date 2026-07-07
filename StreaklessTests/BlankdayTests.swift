import XCTest
@testable import Streakless

final class StreaklessTests: XCTestCase {
    func testCurrentStreakCountsConsecutiveNoSpendDaysBackFromToday() {
        let calendar = Calendar.current
        let today = Date()
        let records = [
            DayRecord(date: today, isNoSpend: true),
            DayRecord(date: calendar.date(byAdding: .day, value: -1, to: today)!, isNoSpend: true),
            DayRecord(date: calendar.date(byAdding: .day, value: -2, to: today)!, isNoSpend: true),
            DayRecord(date: calendar.date(byAdding: .day, value: -3, to: today)!, isNoSpend: false)
        ]
        XCTAssertEqual(StreakCalculator.currentStreak(records: records, asOf: today), 3)
    }

    func testCurrentStreakZeroWhenTodayNotMarked() {
        let calendar = Calendar.current
        let today = Date()
        let records = [
            DayRecord(date: calendar.date(byAdding: .day, value: -1, to: today)!, isNoSpend: true)
        ]
        XCTAssertEqual(StreakCalculator.currentStreak(records: records, asOf: today), 0)
    }

    func testCurrentStreakBreaksOnSpendDay() {
        let calendar = Calendar.current
        let today = Date()
        let records = [
            DayRecord(date: today, isNoSpend: true),
            DayRecord(date: calendar.date(byAdding: .day, value: -1, to: today)!, isNoSpend: false)
        ]
        XCTAssertEqual(StreakCalculator.currentStreak(records: records, asOf: today), 1)
    }

    func testLongestStreakFindsMaxRun() {
        let calendar = Calendar.current
        let base = Date()
        var records: [DayRecord] = []
        // Two separate runs: 3 days, then a gap, then 5 days.
        for offset in 0..<3 {
            records.append(DayRecord(date: calendar.date(byAdding: .day, value: -offset, to: base)!, isNoSpend: true))
        }
        for offset in 10..<15 {
            records.append(DayRecord(date: calendar.date(byAdding: .day, value: -offset, to: base)!, isNoSpend: true))
        }
        XCTAssertEqual(StreakCalculator.longestStreak(records: records), 5)
    }

    @MainActor
    func testMarkDayCreatesRecord() {
        let store = StreaklessStore()
        store.deleteAllData()
        store.markDay(Date(), isNoSpend: true)
        XCTAssertNotNil(store.record(for: Date()))
        XCTAssertTrue(store.record(for: Date())!.isNoSpend)
    }

    @MainActor
    func testFlipTodayTileMarksTodayNoSpend() {
        let store = StreaklessStore()
        store.deleteAllData()
        store.flipTodayTile()
        XCTAssertEqual(store.currentStreak, 1)
    }

    @MainActor
    func testClearDayRemovesRecord() {
        let store = StreaklessStore()
        store.deleteAllData()
        store.markDay(Date(), isNoSpend: true)
        store.clearDay(Date())
        XCTAssertNil(store.record(for: Date()))
    }

    @MainActor
    func testRecentDaysRespectsFreeLimit() {
        let store = StreaklessStore()
        store.deleteAllData()
        let days = store.recentDays(isPro: false)
        XCTAssertEqual(days.count, StreaklessStore.freeHistoryDays)
    }
}
