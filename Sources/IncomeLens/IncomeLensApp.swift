import SwiftUI

@main
struct MeCashApp: App {
    @StateObject private var store = LedgerStore()
    var body: some Scene {
        WindowGroup {
            LocalizedRoot().environmentObject(store)
                .frame(minWidth: 660, minHeight: 560)
                .background(WindowConfigurator().frame(width: 0, height: 0))
        }
        .windowStyle(.hiddenTitleBar).windowToolbarStyle(.unifiedCompact)
        .defaultSize(width: 760, height: 660).windowResizability(.contentMinSize)
        Settings { LocalizedSettings().environmentObject(store) }
    }
}
struct LocalizedRoot: View {
    @EnvironmentObject private var store: LedgerStore
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("appLanguage") private var language = "system"
    @AppStorage("appAppearance") private var appearance = "dark"
    private let timer = Timer.publish(every: 900, on: .main, in: .common).autoconnect()
    var body: some View {
        let _ = (language, appearance)
        ContentView()
            .environment(\.locale, L10n.locale)
            .environment(\.layoutDirection, L10n.isRightToLeft ? .rightToLeft : .leftToRight)
            .preferredColorScheme(AppAppearance(rawValue: appearance)?.colorScheme ?? .dark)
            .safeAreaInset(edge: .bottom) {
                if let issue = store.storageIssue {
                    HStack {
                        Image(systemName: "exclamationmark.triangle")
                        Text(L10n.text(issue)).font(.callout)
                        Button(L10n.text("Retry")) { store.reload() }
                    }.padding(12).frame(maxWidth: .infinity).background(.regularMaterial)
                }
            }
            .onChange(of: scenePhase) { _, phase in if phase == .active { Task { await store.refreshExchangeRate(force: false) } } }
            .onReceive(timer) { _ in if scenePhase == .active { Task { await store.refreshExchangeRate(force: false) } } }
    }
}
struct LocalizedSettings: View {
    @AppStorage("appLanguage") private var language = "system"
    @AppStorage("appAppearance") private var appearance = "dark"
    var body: some View {
        let _ = (language, appearance)
        VStack(alignment: .leading, spacing: 0) {
            SettingsContentView()
            AuthorLinksView().padding(.horizontal, 28).padding(.bottom, 20)
        }.environment(\.locale, L10n.locale)
            .environment(\.layoutDirection, L10n.isRightToLeft ? .rightToLeft : .leftToRight)
            .preferredColorScheme(AppAppearance(rawValue: appearance)?.colorScheme ?? .dark)
    }
}
