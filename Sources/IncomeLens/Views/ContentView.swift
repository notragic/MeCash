import SwiftUI

struct ContentView: View {
    @AppStorage("appLanguage") private var language = "system"
    @AppStorage("appAppearance") private var appearanceRawValue = AppAppearance.dark.rawValue
    @State private var section: AppSection = .today
    @State private var showsSettings = false

    var body: some View {
        let _ = (language, appearanceRawValue)
        Group {
            switch section {
            case .today:
                OverviewView()
                    .transition(.opacity)
            case .analytics:
                AnalyticsView()
                    .transition(.opacity)
            case .history:
                HistoryView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.18), value: section)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button(L10n.text("Entry"), systemImage: "plus") {
                    section = .today
                }
                .help(L10n.text("Add an entry"))
                .disabled(section == .today)

                Button(L10n.text("History"), systemImage: "clock.arrow.circlepath") {
                    section = .history
                }
                .help(L10n.text("View entry history"))
                .disabled(section == .history)

                Button(L10n.text("Charts"), systemImage: "chart.line.uptrend.xyaxis") {
                    section = .analytics
                }
                .help(L10n.text("View charts"))
                .disabled(section == .analytics)

                Button(L10n.text("Settings"), systemImage: "gearshape") {
                    showsSettings = true
                }
                .help(L10n.text("Open settings"))
            }
        }
        .preferredColorScheme(AppAppearance(rawValue: appearanceRawValue)?.colorScheme ?? .dark)
        .sheet(isPresented: $showsSettings) {
            AppSettingsView()
        }
    }
}

private enum AppSection {
    case today
    case analytics
    case history
}
