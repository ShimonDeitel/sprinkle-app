import SwiftUI

/// A simple two-row mouth diagram: the upper arch on top, lower arch on the
/// bottom, ten teeth per row. Tapping a tooth selects it; the selected tooth
/// lifts and glows so it reads clearly even at a glance.
struct ToothPickerView: View {
    @Binding var selection: ToothSlot

    private var upperRow: [ToothSlot] {
        ToothSlot.allCases.filter { $0.arch == .upper }
    }
    private var lowerRow: [ToothSlot] {
        ToothSlot.allCases.filter { $0.arch == .lower }
    }

    var body: some View {
        VStack(spacing: 14) {
            row(upperRow)
            Rectangle()
                .fill(SprinkleColor.hairline)
                .frame(height: 1)
                .padding(.horizontal, 24)
            row(lowerRow)

            Text(selection.label)
                .font(SprinkleFont.headline())
                .foregroundStyle(SprinkleColor.ink)
        }
    }

    private func row(_ teeth: [ToothSlot]) -> some View {
        HStack(spacing: 6) {
            ForEach(teeth, id: \.self) { tooth in
                let isSelected = tooth == selection
                Button {
                    Haptics.select()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { selection = tooth }
                } label: {
                    ToothShape()
                        .fill(isSelected ? SprinkleColor.coin : SprinkleColor.panelRaised)
                        .overlay(
                            ToothShape().stroke(isSelected ? SprinkleColor.coinDeep : SprinkleColor.hairline, lineWidth: 1.25)
                        )
                        .frame(width: 26, height: 32)
                        .scaleEffect(isSelected ? 1.18 : 1.0)
                        .shadow(color: isSelected ? SprinkleColor.coin.opacity(0.6) : .clear, radius: 6, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tooth.label)
            }
        }
    }
}
