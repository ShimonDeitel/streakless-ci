import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var purchases: PurchaseManager
    @Environment(\.dismiss) private var dismiss
    @State private var purchasing = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.charcoalDeep.ignoresSafeArea()

                VStack(spacing: 24) {
                    Image(systemName: "square.grid.3x3.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Theme.lime)
                        .padding(.top, 40)

                    Text("Streakless Pro")
                        .font(Theme.titleFont)
                        .foregroundStyle(.white)

                    VStack(alignment: .leading, spacing: 14) {
                        featureRow("calendar", "Full heatmap history")
                        featureRow("chart.bar.fill", "Longest-streak insights")
                        featureRow("sparkles", "Support future updates")
                    }
                    .padding(.horizontal, 32)

                    Spacer()

                    Button {
                        purchasing = true
                        Task {
                            await purchases.purchase()
                            purchasing = false
                            if purchases.isPro { dismiss() }
                        }
                    } label: {
                        HStack {
                            if purchasing {
                                ProgressView()
                            } else {
                                Text(purchases.product.map { "\($0.displayPrice)/month" } ?? "Unlock Pro")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Theme.lime)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(purchasing || purchases.product == nil)
                    .padding(.horizontal, 24)
                    .accessibilityIdentifier("paywallPurchaseButton")

                    Button("Restore Purchases") {
                        Task { await purchases.restore() }
                    }
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.bottom, 24)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func featureRow(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.lime)
                .frame(width: 24)
            Text(text)
                .foregroundStyle(.white)
        }
    }
}

#Preview {
    PaywallView().environmentObject(PurchaseManager())
}
