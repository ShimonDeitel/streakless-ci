import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            HeatmapView()
                .tabItem {
                    Label("Home", systemImage: "square.grid.3x3.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(Theme.lime)
    }
}

#Preview {
    RootTabView()
        .environmentObject(StreaklessStore())
        .environmentObject(PurchaseManager())
}
