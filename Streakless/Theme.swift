import SwiftUI

/// Streakless palette: charcoal grid + lime-green growth streaks.
/// Distinct from every prior app (no mint/copper, no slate/gold, no terracotta/denim).
enum Theme {
    static let charcoal = Color(red: 0.16, green: 0.17, blue: 0.18)
    static let charcoalDeep = Color(red: 0.09, green: 0.10, blue: 0.11)
    static let lime = Color(red: 0.55, green: 0.85, blue: 0.28)
    static let limeBright = Color(red: 0.68, green: 0.95, blue: 0.38)
    static let cellEmpty = Color(red: 0.24, green: 0.25, blue: 0.27)
    static let cellSpent = Color(red: 0.70, green: 0.30, blue: 0.26)
    static let ink = Color.white
    static let background = Color(red: 0.98, green: 0.98, blue: 0.98)
    static let cardBackground = Color.white

    static let titleFont = Font.system(size: 28, weight: .bold, design: .rounded)
    static let bodyFont = Font.system(size: 17, weight: .regular, design: .rounded)
    static let numberFont = Font.system(size: 48, weight: .heavy, design: .rounded)
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(TapGesture().onEnded {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        })
    }
}
