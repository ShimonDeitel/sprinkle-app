import SwiftUI
import PhotosUI

struct AddToothView: View {
    let kid: Kid
    var onLogged: (ToothRecord) -> Void

    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    @State private var tooth: ToothSlot = .upperLeftCentralIncisor
    @State private var dateLost = Date()
    @State private var amountText = ""
    @State private var note = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoImage: UIImage?
    @FocusState private var amountFocused: Bool
    @FocusState private var noteFocused: Bool

    private var suggestedAmount: Double {
        let existingCount = appModel.records(for: kid.id).count
        return PayoutCalculator.benchmarkAmount(
            isFirstTooth: PayoutCalculator.isFirstTooth(existingCount: existingCount),
            kind: tooth.kind
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    MoonPanel {
                        SectionLabel(text: "Which tooth?")
                        ToothPickerView(selection: $tooth)
                            .frame(maxWidth: .infinity)
                    }

                    MoonPanel {
                        SectionLabel(text: "When was it lost?")
                        DatePicker("Date", selection: $dateLost, displayedComponents: .date)
                            .labelsHidden()
                            .datePickerStyle(.graphical)
                            .tint(SprinkleColor.moonlight)
                    }

                    MoonPanel {
                        SectionLabel(text: "Going rate benchmark: \(suggestedAmount.formatted(.currency(code: "USD")))")
                        HStack {
                            Text("$")
                                .font(SprinkleFont.value())
                                .foregroundStyle(SprinkleColor.coinDeep)
                            TextField("Amount", text: $amountText)
                                .keyboardType(.decimalPad)
                                .focused($amountFocused)
                                .font(SprinkleFont.value())
                        }
                        Button("Use suggested amount") {
                            amountText = String(format: "%.2f", suggestedAmount)
                        }
                        .font(SprinkleFont.caption())
                        .foregroundStyle(SprinkleColor.moonlight)
                    }

                    MoonPanel {
                        SectionLabel(text: "Photo (optional)")
                        if let photoImage {
                            Image(uiImage: photoImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 160)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        PhotosPicker(selection: $photoItem, matching: .images) {
                            Label(photoImage == nil ? "Choose a Photo" : "Change Photo", systemImage: "photo.on.rectangle")
                        }
                        .font(SprinkleFont.body())
                        .foregroundStyle(SprinkleColor.moonlight)
                    }

                    MoonPanel {
                        SectionLabel(text: "Note (optional)")
                        TextField("e.g. wiggled loose for a week", text: $note, axis: .vertical)
                            .focused($noteFocused)
                            .font(SprinkleFont.body())
                    }
                }
                .padding(16)
            }
            .background(SprinkleColor.night.ignoresSafeArea())
            .dismissKeyboardOnTap()
            .navigationTitle("Log a Tooth")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() } }
            }
            .onAppear {
                amountText = String(format: "%.2f", suggestedAmount)
            }
            .onChange(of: photoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self), let uiImage = UIImage(data: data) {
                        photoImage = uiImage
                    }
                }
            }
        }
    }

    private func save() {
        let amount = Double(amountText) ?? suggestedAmount
        let photoFileName = photoImage.flatMap { PhotoStore.save($0) }
        let record = appModel.logTooth(
            kidID: kid.id, tooth: tooth, dateLost: dateLost, amount: amount,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines), photoFileName: photoFileName
        )
        if appModel.remindersEnabled {
            NotificationService.scheduleTonightReminder(
                kidName: kid.name, toothLabel: tooth.label, id: record.id.uuidString
            )
        }
        Haptics.success()
        dismiss()
        onLogged(record)
    }
}
