import SwiftUI

/// The signature moment: a fairy flies in trailing sparkles, then the tooth flips
/// over and becomes a coin. Meant to be shown to the kid the next morning (or just
/// enjoyed by the parent) — pure animation, no photo required.
struct FairyRevealView: View {
    let record: ToothRecord

    @Environment(\.dismiss) private var dismiss
    @State private var fairyProgress: CGFloat = 0
    @State private var flipped = false
    @State private var sparkleOpacity: Double = 0
    @State private var titleOpacity: Double = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [SprinkleColor.skyTop, SprinkleColor.skyDeep], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            starField

            VStack(spacing: 28) {
                Spacer()

                ZStack {
                    ToothShape()
                        .fill(SprinkleColor.sparkle)
                        .overlay(ToothShape().stroke(SprinkleColor.coinDeep.opacity(0.4), lineWidth: 2))
                        .frame(width: 110, height: 140)
                        .opacity(flipped ? 0 : 1)
                        .rotation3DEffect(.degrees(flipped ? 90 : 0), axis: (x: 0, y: 1, z: 0))

                    CoinView(diameter: 150)
                        .opacity(flipped ? 1 : 0)
                        .rotation3DEffect(.degrees(flipped ? 0 : -90), axis: (x: 0, y: 1, z: 0))
                }
                .animation(.spring(response: 0.55, dampingFraction: 0.65), value: flipped)

                VStack(spacing: 6) {
                    Text(flipped ? "Left behind" : "The fairy is here")
                        .font(SprinkleFont.title(24))
                        .foregroundStyle(.white)
                    if flipped {
                        AmountText(amount: record.amount, font: SprinkleFont.title(30))
                        Text("for \(record.tooth.label.lowercased())")
                            .font(SprinkleFont.body())
                            .foregroundStyle(.white.opacity(0.75))
                    }
                }
                .opacity(titleOpacity)

                Spacer()

                Button("Done") {
                    Haptics.tap()
                    dismiss()
                }
                .buttonStyle(PillButtonStyle(tint: SprinkleColor.coin))
                .padding(.horizontal, 40)
                .opacity(titleOpacity)
            }
            .padding(.bottom, 24)

            fairy
        }
        .onAppear { runSequence() }
    }

    private var starField: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<18, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(Double.random(in: 0.25...0.7)))
                        .frame(width: CGFloat.random(in: 2...4))
                        .position(
                            x: CGFloat(i) / 18 * geo.size.width + CGFloat.random(in: -10...10),
                            y: CGFloat((i * 37) % 100) / 100 * geo.size.height * 0.6 + 40
                        )
                }
            }
        }
    }

    /// The fairy: a small glowing body with two wing shapes, flying in an arc
    /// across the top of the screen while leaving a fading sparkle trail.
    private var fairy: some View {
        GeometryReader { geo in
            let x = geo.size.width * (0.1 + 0.8 * fairyProgress)
            let y = 130 + sin(fairyProgress * .pi) * -50

            ZStack {
                ForEach(0..<6, id: \.self) { i in
                    let trailFrac = max(0, fairyProgress - CGFloat(i) * 0.05)
                    let tx = geo.size.width * (0.1 + 0.8 * trailFrac)
                    let ty = 130 + sin(trailFrac * .pi) * -50
                    SparkleShape()
                        .fill(SprinkleColor.sparkle.opacity(sparkleOpacity * (1 - Double(i) / 6)))
                        .frame(width: 14 - CGFloat(i), height: 14 - CGFloat(i))
                        .position(x: tx, y: ty)
                }

                fairyBody
                    .position(x: x, y: y)
                    .opacity(sparkleOpacity)
            }
        }
    }

    private var fairyBody: some View {
        ZStack {
            Ellipse()
                .fill(Color.white.opacity(0.55))
                .frame(width: 30, height: 18)
                .rotationEffect(.degrees(-20))
                .offset(x: -8, y: -4)
            Ellipse()
                .fill(Color.white.opacity(0.55))
                .frame(width: 30, height: 18)
                .rotationEffect(.degrees(20))
                .offset(x: 8, y: -4)
            Circle()
                .fill(SprinkleColor.sparkle)
                .frame(width: 16, height: 16)
                .shadow(color: SprinkleColor.sparkle, radius: 8)
        }
    }

    private func runSequence() {
        sparkleOpacity = 0
        withAnimation(.easeOut(duration: 0.3)) { sparkleOpacity = 1 }
        withAnimation(.easeInOut(duration: 1.4)) { fairyProgress = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            flipped = true
            withAnimation(.easeOut(duration: 0.3)) { titleOpacity = 1 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.6)) { sparkleOpacity = 0 }
        }
    }
}
