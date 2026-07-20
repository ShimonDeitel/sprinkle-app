import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: Store
    @State private var showAddTooth = false
    @State private var showAddKidSheet = false
    @State private var newKidName = ""
    @State private var showPaywall = false
    @State private var revealRecord: ToothRecord?

    private var kids: [Kid] { appModel.kids() }
    private var selectedKid: Kid? {
        kids.first { $0.id == appModel.selectedKidID } ?? kids.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                KidPickerBar(
                    kids: kids,
                    selectedKidID: Binding(get: { selectedKid?.id }, set: { appModel.selectedKidID = $0 }),
                    isPro: store.isPro,
                    onAddKid: { showAddKidSheet = true },
                    onNeedsPro: { showPaywall = true }
                )

                if AdsManager.adsEnabled(isPro: store.isPro) {
                    HouseBannerView()
                }

                if let kid = selectedKid {
                    Button {
                        Haptics.tap()
                        showAddTooth = true
                    } label: {
                        Label("Log a Lost Tooth", systemImage: "sparkles")
                    }
                    .buttonStyle(PillButtonStyle())

                    let records = PayoutCalculator.historyOrdered(appModel.records(for: kid.id), for: kid.id)

                    MoonPanel {
                        SectionLabel(text: "Going rate benchmark")
                        Text("Most families leave around $5.00 per tooth — a little more for a first tooth or a molar. Sprinkle suggests an amount automatically when you log one.")
                            .font(SprinkleFont.body())
                            .foregroundStyle(SprinkleColor.inkMuted)
                    }

                    if store.isPro {
                        MoonPanel(glow: true) {
                            SectionLabel(text: "\(kid.name)'s total left")
                            AmountText(amount: PayoutCalculator.total(records), font: SprinkleFont.title())
                        }
                    }

                    SectionLabel(text: "Recent teeth")
                    if records.isEmpty {
                        Text("No teeth logged yet for \(kid.name).")
                            .font(SprinkleFont.body())
                            .foregroundStyle(SprinkleColor.inkMuted)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(records.prefix(8)) { record in
                                ToothRow(record: record)
                            }
                        }
                    }
                } else {
                    Text("Add a kid to start logging teeth.")
                        .font(SprinkleFont.body())
                        .foregroundStyle(SprinkleColor.inkMuted)
                }
            }
            .padding(16)
        }
        .background(SprinkleColor.night.ignoresSafeArea())
        .sheet(isPresented: $showAddTooth) {
            if let kid = selectedKid {
                AddToothView(kid: kid) { record in
                    revealRecord = record
                }
            }
        }
        .fullScreenCover(item: $revealRecord) { record in
            FairyRevealView(record: record)
        }
        .sheet(isPresented: $showAddKidSheet) {
            AddKidSheet(name: $newKidName) { name in
                appModel.addKid(name: name, colorIndex: kids.count)
                newKidName = ""
                showAddKidSheet = false
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .onAppear {
            #if DEBUG
            if ProcessInfo.processInfo.environment["SPRINKLE_SEED_SCREENSHOTS"] != "1" {
                NotificationService.requestAuthorization()
            }
            #else
            NotificationService.requestAuthorization()
            #endif
        }
    }
}

private struct ToothRow: View {
    let record: ToothRecord
    var body: some View {
        MoonPanel {
            HStack {
                ToothShape()
                    .fill(SprinkleColor.moonlight.opacity(0.25))
                    .overlay(ToothShape().stroke(SprinkleColor.moonlight, lineWidth: 1.25))
                    .frame(width: 22, height: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(record.tooth.label)
                        .font(SprinkleFont.headline(14))
                        .foregroundStyle(SprinkleColor.ink)
                    Text(record.dateLost.formatted(date: .abbreviated, time: .omitted))
                        .font(SprinkleFont.caption())
                        .foregroundStyle(SprinkleColor.inkMuted)
                }
                Spacer()
                AmountText(amount: record.amount, font: SprinkleFont.headline())
            }
        }
    }
}

private struct AddKidSheet: View {
    @Binding var name: String
    var onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Kid's name") {
                    TextField("Name", text: $name)
                }
            }
            .navigationTitle("Add Kid")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave(name.trimmingCharacters(in: .whitespaces)) }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .dismissKeyboardOnTap()
        }
    }
}
