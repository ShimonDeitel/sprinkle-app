import SwiftUI

/// Pro: a chronological timeline of every tooth lost over the years, plus the
/// per-kid payout total and history — free tier sees a locked preview here.
struct SmileMapView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: Store
    @State private var showPaywall = false

    private var kids: [Kid] { appModel.kids() }
    private var selectedKid: Kid? {
        kids.first { $0.id == appModel.selectedKidID } ?? kids.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if !store.isPro {
                    lockedPreview
                } else if let kid = selectedKid {
                    let timeline = PayoutCalculator.timelineOrdered(appModel.records(for: kid.id), for: kid.id)

                    MoonPanel(glow: true) {
                        SectionLabel(text: "\(kid.name)'s total left")
                        AmountText(amount: PayoutCalculator.total(appModel.records(for: kid.id)), font: SprinkleFont.title())
                        Text("\(timeline.count) tooth\(timeline.count == 1 ? "" : "'s") logged")
                            .font(SprinkleFont.caption())
                            .foregroundStyle(SprinkleColor.inkMuted)
                    }

                    SectionLabel(text: "Timeline")
                    if timeline.isEmpty {
                        Text("Log a tooth to start \(kid.name)'s smile map.")
                            .font(SprinkleFont.body())
                            .foregroundStyle(SprinkleColor.inkMuted)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(timeline.enumerated()), id: \.element.id) { index, record in
                                TimelineRow(record: record, isFirst: index == 0, isLast: index == timeline.count - 1)
                            }
                        }
                    }
                } else {
                    Text("Add a kid on the Log tab first.")
                        .font(SprinkleFont.body())
                        .foregroundStyle(SprinkleColor.inkMuted)
                }
            }
            .padding(16)
        }
        .background(SprinkleColor.night.ignoresSafeArea())
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private var lockedPreview: some View {
        MoonPanel(glow: true) {
            SectionLabel(text: "Sprinkle Pro")
            Text("Unlock the smile-map timeline and a running payout total for every kid.")
                .font(SprinkleFont.body())
                .foregroundStyle(SprinkleColor.inkMuted)
            Button("See Pro") { showPaywall = true }
                .buttonStyle(PillButtonStyle(tint: SprinkleColor.coin))
        }
    }
}

private struct TimelineRow: View {
    let record: ToothRecord
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Rectangle().fill(SprinkleColor.hairline).frame(width: 2, height: isFirst ? 10 : 20).opacity(isFirst ? 0 : 1)
                Circle().fill(SprinkleColor.moonlight).frame(width: 12, height: 12)
                Rectangle().fill(SprinkleColor.hairline).frame(width: 2).opacity(isLast ? 0 : 1)
            }
            .frame(width: 12)

            MoonPanel {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(record.tooth.label).font(SprinkleFont.headline(14)).foregroundStyle(SprinkleColor.ink)
                        Text(record.dateLost.formatted(date: .abbreviated, time: .omitted))
                            .font(SprinkleFont.caption())
                            .foregroundStyle(SprinkleColor.inkMuted)
                        if !record.note.isEmpty {
                            Text(record.note).font(SprinkleFont.caption()).foregroundStyle(SprinkleColor.inkMuted)
                        }
                    }
                    Spacer()
                    AmountText(amount: record.amount)
                }
            }
            .padding(.bottom, 12)
        }
    }
}
