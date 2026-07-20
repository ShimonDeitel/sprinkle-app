import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appModel: AppModel
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @AppStorage("sprinkle.theme") private var themeRaw = AppTheme.system.rawValue
    @State private var showPaywall = false
    @State private var showDeleteConfirm = false
    @State private var kidToDelete: Kid?

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $themeRaw) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.label).tag(theme.rawValue)
                        }
                    }
                }

                Section("Reminders") {
                    Toggle("Evening tooth-fairy reminder", isOn: $appModel.remindersEnabled)
                    Text("When you log a tooth, Sprinkle schedules a local reminder for that evening so you don't forget the visit.")
                        .font(SprinkleFont.caption())
                        .foregroundStyle(SprinkleColor.inkMuted)
                }

                Section("Kids") {
                    ForEach(appModel.kids()) { kid in
                        HStack {
                            KidAvatar(kid: kid, size: 26)
                            Text(kid.name)
                            Spacer()
                        }
                        .swipeActions {
                            Button("Delete", role: .destructive) { kidToDelete = kid }
                        }
                    }
                }

                Section("Subscription") {
                    if store.isPro {
                        Label("Sprinkle Pro is active", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(SprinkleColor.moonlight)
                    } else {
                        Button("Upgrade to Sprinkle Pro") { showPaywall = true }
                    }
                    Button("Restore Purchases") { Task { await store.restore() } }
                }

                Section("Legal") {
                    Link("Privacy Policy", destination: URL(string: "https://shimondeitel.github.io/sprinkle-app/privacy.html")!)
                    Link("Terms of Use", destination: URL(string: "https://shimondeitel.github.io/sprinkle-app/terms.html")!)
                }

                Section("More Apps") {
                    ForEach(MoreApps.others(than: "Sprinkle - Tooth Fairy Tracker")) { app in
                        Link(app.name, destination: app.url)
                    }
                }

                Section {
                    Button("Delete All Data", role: .destructive) { showDeleteConfirm = true }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
            .confirmationDialog("Delete all Sprinkle data? This can't be undone.", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                Button("Delete Everything", role: .destructive) { appModel.deleteAllData() }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog(
                kidToDelete.map { "Delete \($0.name) and all of their logged teeth?" } ?? "",
                isPresented: Binding(get: { kidToDelete != nil }, set: { if !$0 { kidToDelete = nil } }),
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let kid = kidToDelete { appModel.deleteKid(kid) }
                    kidToDelete = nil
                }
                Button("Cancel", role: .cancel) { kidToDelete = nil }
            }
        }
    }
}
