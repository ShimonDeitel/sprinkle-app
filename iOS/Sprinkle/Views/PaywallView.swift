import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var working = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    CoinView(diameter: 100)
                        .padding(.top, 12)

                    Text("Sprinkle Pro")
                        .font(SprinkleFont.title())
                        .foregroundStyle(SprinkleColor.ink)

                    VStack(alignment: .leading, spacing: 14) {
                        featureRow(icon: "person.2.fill", text: "Multiple kids, each with their own log")
                        featureRow(icon: "chart.xyaxis.line", text: "Smile-map timeline across the years")
                        featureRow(icon: "dollarsign.circle.fill", text: "Per-kid payout history and running total")
                    }
                    .padding(.horizontal, 8)

                    Button {
                        Task {
                            working = true
                            let success = await store.purchase()
                            working = false
                            if success { dismiss() }
                        }
                    } label: {
                        if working {
                            ProgressView().tint(.white)
                        } else {
                            Text("Subscribe — \(store.displayPrice)/month")
                        }
                    }
                    .buttonStyle(PillButtonStyle(tint: SprinkleColor.coin))
                    .disabled(working)

                    Button("Restore Purchases") {
                        Task { await store.restore() }
                    }
                    .font(SprinkleFont.caption())
                    .foregroundStyle(SprinkleColor.moonlight)
                }
                .padding(20)
            }
            .background(SprinkleColor.night.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
            }
        }
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(SprinkleColor.moonlight).frame(width: 22)
            Text(text).font(SprinkleFont.body()).foregroundStyle(SprinkleColor.ink)
        }
    }
}
