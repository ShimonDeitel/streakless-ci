import SwiftUI

@main
struct StreaklessApp: App {
    @StateObject private var store = StreaklessStore()
    @StateObject private var purchases = PurchaseManager()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
        }
    }
}
