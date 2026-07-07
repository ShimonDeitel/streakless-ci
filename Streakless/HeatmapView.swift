import SwiftUI

/// Main screen: a Wordle/Lights-Out style grid of charcoal tiles. Tapping
/// "Flip Today's Tile" is the quirky gimmick — instead of just recoloring a
/// dot, today's tile visibly flips (3D rotation) from charcoal to lime,
/// making logging a no-spend day feel like a satisfying board-game move.
struct HeatmapView: View {
    @EnvironmentObject private var store: StreaklessStore
    @EnvironmentObject private var purchases: PurchaseManager
    @State private var sheetMode: StreaklessSheetMode?
    @State private var flipToday = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.charcoalDeep.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        streakHeader

                        flipTodayButton

                        heatmapGrid

                        if !purchases.isPro {
                            Button {
                                sheetMode = .paywall
                            } label: {
                                Text("Unlock full history with Pro")
                                    .font(.caption.bold())
                                    .foregroundStyle(Theme.lime)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("unlockHistoryButton")
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Streakless")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $sheetMode) { mode in
                switch mode {
                case .paywall:
                    PaywallView().environmentObject(purchases)
                case .dayDetail(let date):
                    DayDetailSheet(
                        date: date,
                        existing: store.record(for: date),
                        onMark: { isNoSpend in store.markDay(date, isNoSpend: isNoSpend) },
                        onClear: { store.clearDay(date) }
                    )
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var streakHeader: some View {
        VStack(spacing: 8) {
            Text("\(store.currentStreak)")
                .font(Theme.numberFont)
                .foregroundStyle(Theme.lime)
            Text("day\(store.currentStreak == 1 ? "" : "s") no-spend streak")
                .font(Theme.bodyFont)
                .foregroundStyle(.white.opacity(0.7))
            Text("Longest streak: \(store.longestStreak)")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("streakHeader")
    }

    private var flipTodayButton: some View {
        Button {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                flipToday.toggle()
            }
            store.flipTodayTile()
        } label: {
            Label("Flip Today's Tile", systemImage: "square.on.square")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Theme.lime)
                .foregroundStyle(.black)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .rotation3DEffect(.degrees(flipToday ? 360 : 0), axis: (x: 0, y: 1, z: 0))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("flipTodayButton")
    }

    private var heatmapGrid: some View {
        let days = store.recentDays(isPro: purchases.isPro)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(days, id: \.self) { day in
                tile(for: day)
            }
        }
        .padding()
        .background(Theme.charcoal)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private func tile(for day: Date) -> some View {
        let record = store.record(for: day)
        let color: Color
        if let record {
            color = record.isNoSpend ? Theme.lime : Theme.cellSpent
        } else {
            color = Theme.cellEmpty
        }
        return RoundedRectangle(cornerRadius: 6)
            .fill(color)
            .aspectRatio(1, contentMode: .fit)
            .onTapGesture {
                sheetMode = .dayDetail(day)
            }
            .accessibilityIdentifier("tile_\(DayRecord.dayKey(for: day))")
    }
}

#Preview {
    HeatmapView()
        .environmentObject(StreaklessStore())
        .environmentObject(PurchaseManager())
}
