import SwiftUI

/// A simple four-point sparkle glyph, drawn as a vector path (no emoji, no image
/// assets) — used for the fairy's trail and decorative accents throughout.
struct SparkleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let cx = rect.midX, cy = rect.midY
        var p = Path()
        p.move(to: CGPoint(x: cx, y: rect.minY))
        p.addLine(to: CGPoint(x: cx + w * 0.14, y: cy - h * 0.14))
        p.addLine(to: CGPoint(x: rect.maxX, y: cy))
        p.addLine(to: CGPoint(x: cx + w * 0.14, y: cy + h * 0.14))
        p.addLine(to: CGPoint(x: cx, y: rect.maxY))
        p.addLine(to: CGPoint(x: cx - w * 0.14, y: cy + h * 0.14))
        p.addLine(to: CGPoint(x: rect.minX, y: cy))
        p.addLine(to: CGPoint(x: cx - w * 0.14, y: cy - h * 0.14))
        p.closeSubpath()
        return p
    }
}

/// A rounded molar-style tooth silhouette, drawn as a vector path.
struct ToothShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + w * 0.5, y: rect.minY))
        p.addCurve(to: CGPoint(x: rect.minX, y: rect.minY + h * 0.42),
                   control1: CGPoint(x: rect.minX + w * 0.1, y: rect.minY),
                   control2: CGPoint(x: rect.minX, y: rect.minY + h * 0.2))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.34, y: rect.maxY),
                   control1: CGPoint(x: rect.minX, y: rect.minY + h * 0.68),
                   control2: CGPoint(x: rect.minX + w * 0.16, y: rect.maxY))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.5, y: rect.minY + h * 0.62),
                   control1: CGPoint(x: rect.minX + w * 0.44, y: rect.maxY),
                   control2: CGPoint(x: rect.minX + w * 0.46, y: rect.minY + h * 0.78))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.66, y: rect.maxY),
                   control1: CGPoint(x: rect.minX + w * 0.54, y: rect.minY + h * 0.78),
                   control2: CGPoint(x: rect.minX + w * 0.56, y: rect.maxY))
        p.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + h * 0.42),
                   control1: CGPoint(x: rect.minX + w * 0.84, y: rect.maxY),
                   control2: CGPoint(x: rect.maxX, y: rect.minY + h * 0.68))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.5, y: rect.minY),
                   control1: CGPoint(x: rect.maxX, y: rect.minY + h * 0.2),
                   control2: CGPoint(x: rect.minX + w * 0.9, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

/// A gold coin, drawn as a vector path with an embossed star — the tooth's
/// "after" state on the fairy-reveal screen.
struct CoinView: View {
    var diameter: CGFloat = 120
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [SprinkleColor.sparkle, SprinkleColor.coin], startPoint: .top, endPoint: .bottom))
            Circle()
                .strokeBorder(SprinkleColor.coinDeep, lineWidth: diameter * 0.045)
            Circle()
                .inset(by: diameter * 0.14)
                .strokeBorder(SprinkleColor.coinDeep.opacity(0.55), lineWidth: diameter * 0.02)
            SparkleShape()
                .fill(SprinkleColor.coinDeep.opacity(0.85))
                .frame(width: diameter * 0.34, height: diameter * 0.34)
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: SprinkleColor.coin.opacity(0.5), radius: diameter * 0.12, y: diameter * 0.04)
    }
}

/// The small circular initial avatar used in the kid picker.
struct KidAvatar: View {
    let kid: Kid
    var size: CGFloat = 34
    var selected: Bool = false

    static let palette: [Color] = [
        SprinkleColor.moonlight, SprinkleColor.coin,
        Color(hex: 0x6FC7B8), Color(hex: 0xE28FB0), Color(hex: 0x8FA6E2),
    ]

    var body: some View {
        Circle()
            .fill(Self.palette[kid.colorIndex % Self.palette.count])
            .overlay(
                Text(kid.name.prefix(1).uppercased())
                    .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            )
            .overlay(
                Circle().strokeBorder(Color.white, lineWidth: selected ? 2.5 : 0)
            )
            .frame(width: size, height: size)
    }
}

/// Horizontal row of kid avatars; tapping selects. Adding more than the free
/// limit routes to the paywall via `onNeedsPro`.
struct KidPickerBar: View {
    let kids: [Kid]
    @Binding var selectedKidID: UUID?
    var isPro: Bool
    var onAddKid: () -> Void
    var onNeedsPro: () -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(kids) { kid in
                    Button {
                        Haptics.select()
                        selectedKidID = kid.id
                    } label: {
                        VStack(spacing: 4) {
                            KidAvatar(kid: kid, selected: kid.id == selectedKidID)
                            Text(kid.name)
                                .font(SprinkleFont.caption())
                                .foregroundStyle(SprinkleColor.ink)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    Haptics.tap()
                    if isPro || kids.count < AppModel.freeKidLimit {
                        onAddKid()
                    } else {
                        onNeedsPro()
                    }
                } label: {
                    VStack(spacing: 4) {
                        Circle()
                            .strokeBorder(SprinkleColor.moonlight, style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                            .frame(width: 34, height: 34)
                            .overlay(Image(systemName: "plus").font(.system(size: 14, weight: .bold)).foregroundStyle(SprinkleColor.moonlight))
                        Text("Add").font(SprinkleFont.caption()).foregroundStyle(SprinkleColor.inkMuted)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 2)
        }
    }
}

/// A currency amount rendered in the coin-gold accent.
struct AmountText: View {
    let amount: Double
    var font: Font = SprinkleFont.value()
    var body: some View {
        Text(amount, format: .currency(code: "USD"))
            .font(font)
            .foregroundStyle(SprinkleColor.coinDeep)
    }
}
