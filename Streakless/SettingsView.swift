import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: StreaklessStore
    @EnvironmentObject private var purchases: PurchaseManager
    @AppStorage("streakless_haptics_enabled") private var hapticsEnabled: Bool = true
    @AppStorage("streakless_reminder_enabled") private var reminderEnabled: Bool = false

    @State private var showingDeleteConfirm = false
    @State private var sheetMode: StreaklessSheetMode?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if purchases.isPro {
                        HStack {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.lime)
                            Text("Streakless Pro active")
                        }
                    } else {
                        Button {
                            sheetMode = .paywall
                        } label: {
                            HStack {
                                Image(systemName: "star.fill").foregroundStyle(Theme.lime)
                                Text("Unlock Streakless Pro")
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("settingsUnlockProButton")
                    }
                }

                Section("Streak") {
                    Text("Current: \(store.currentStreak) days")
                        .foregroundStyle(.secondary)
                    Text("Longest: \(store.longestStreak) days")
                        .foregroundStyle(.secondary)
                    Text(purchases.isPro ? "Full history unlocked" : "Free plan shows the last \(StreaklessStore.freeHistoryDays) days")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Preferences") {
                    Toggle(isOn: $hapticsEnabled) {
                        Label("Haptics", systemImage: "hand.tap.fill")
                    }
                    .tint(Theme.lime)

                    Toggle(isOn: $reminderEnabled) {
                        Label("Remind me each evening", systemImage: "bell.badge.fill")
                    }
                    .tint(Theme.lime)
                    .accessibilityIdentifier("reminderToggle")

                    Button {
                        Task { await purchases.restore() }
                    } label: {
                        Label("Restore Purchases", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.plain)
                }

                Section("About") {
                    Link(destination: URL(string: "https://shimondeitel.github.io/streakless-site/privacy.html")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                    }
                    Link(destination: URL(string: "https://shimondeitel.github.io/streakless-site/terms.html")!) {
                        Label("Terms of Use", systemImage: "doc.text.fill")
                    }
                    Link(destination: URL(string: "mailto:s0533495227@gmail.com")!) {
                        Label("Contact Support", systemImage: "envelope.fill")
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showingDeleteConfirm = true
                    } label: {
                        Label("Delete All Data", systemImage: "trash.fill")
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Settings")
            .sheet(item: $sheetMode) { mode in
                if case .paywall = mode {
                    PaywallView().environmentObject(purchases)
                }
            }
            .alert("Delete All Data?", isPresented: $showingDeleteConfirm) {
                Button("Cancel", role: .cancel) {}
                Button("Delete Everything", role: .destructive) {
                    store.deleteAllData()
                }
            } message: {
                Text("This permanently removes every logged day. This cannot be undone.")
            }
        }
        .dismissKeyboardOnTap()
    }
}

#Preview {
    SettingsView()
        .environmentObject(StreaklessStore())
        .environmentObject(PurchaseManager())
}
