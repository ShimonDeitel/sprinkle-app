import SwiftUI

struct RootView: View {
    @AppStorage("sprinkle.theme") private var themeRaw = AppTheme.system.rawValue
    @EnvironmentObject private var appModel: AppModel
    @State private var showSettings = false

    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
                    .navigationTitle("Sprinkle")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { settingsToolbar }
            }
            .tabItem { Label("Log", systemImage: "moon.stars.fill") }

            NavigationStack {
                SmileMapView()
                    .navigationTitle("Smile Map")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { settingsToolbar }
            }
            .tabItem { Label("Smile Map", systemImage: "chart.xyaxis.line") }
        }
        .tint(SprinkleColor.moonlight)
        .preferredColorScheme(AppTheme(rawValue: themeRaw)?.colorScheme)
        .sheet(isPresented: $showSettings) { SettingsView() }
        .onAppear {
            if appModel.kids().isEmpty {
                appModel.addKid(name: "My Kid", colorIndex: 0)
            }
        }
    }

    @ToolbarContentBuilder
    private var settingsToolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                Haptics.tap()
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
            }
            .accessibilityLabel("Settings")
        }
    }
}
