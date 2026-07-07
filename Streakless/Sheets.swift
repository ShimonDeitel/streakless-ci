import SwiftUI

enum StreaklessSheetMode: Identifiable {
    case dayDetail(Date)
    case paywall

    var id: String {
        switch self {
        case .dayDetail(let date): return "dayDetail_\(DayRecord.dayKey(for: date))"
        case .paywall: return "paywall"
        }
    }
}

struct DayDetailSheet: View {
    let date: Date
    let existing: DayRecord?
    let onMark: (Bool) -> Void
    let onClear: () -> Void

    @Environment(\.dismiss) private var dismiss

    private var dateLabel: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        return formatter.string(from: date)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(dateLabel)
                    .font(.headline)
                    .padding(.top, 24)

                Button {
                    onMark(true)
                    dismiss()
                } label: {
                    Label("No-Spend Day", systemImage: "checkmark.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.lime)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("markNoSpendButton")

                Button {
                    onMark(false)
                    dismiss()
                } label: {
                    Label("I Spent Today", systemImage: "xmark.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.cellSpent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("markSpentButton")

                if existing != nil {
                    Button(role: .destructive) {
                        onClear()
                        dismiss()
                    } label: {
                        Text("Clear this day")
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("clearDayButton")
                }

                Spacer()
            }
            .padding(.horizontal, 24)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
