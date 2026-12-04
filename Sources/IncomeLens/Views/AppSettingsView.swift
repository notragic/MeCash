import SwiftUI

enum AppAppearance: String { case dark, light
    var colorScheme: ColorScheme { self == .light ? .light : .dark }
}
struct AppSettingsView: View {
    @AppStorage("appLanguage") private var language = "system"
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        let _ = language
        VStack(spacing: 0) {
            SettingsContentView()
            Divider()
            HStack {
                AuthorLinksView()
                Spacer()
                Button(L10n.text("Done")) { dismiss() }.keyboardShortcut(.defaultAction)
            }.padding(16)
        }.frame(width: 480)
        .environment(\.locale, L10n.locale)
        .environment(\.layoutDirection, L10n.isRightToLeft ? .rightToLeft : .leftToRight)
    }
}
struct SettingsContentView: View {
    @AppStorage("appLanguage") private var language = "system"
    @AppStorage("homeCurrency") private var home = ""
    @AppStorage("quoteCurrency") private var reference = ""
    @AppStorage("expensesEnabled") private var expensesEnabled = false
    @AppStorage("appAppearance") private var appearance = "dark"
    private var homeSelection: Binding<String> {
        Binding(get: { CurrencyPreferences.home.rawValue }, set: { home = $0 })
    }
    private var referenceSelection: Binding<String> {
        Binding(get: { CurrencyPreferences.reference.rawValue }, set: { reference = $0 })
    }
    var body: some View {
        let _ = (language, home, reference, expensesEnabled, appearance)
        VStack(spacing: 24) {
            HStack {
                Text(L10n.text("Language"))
                Spacer(minLength: 24)
                Picker(L10n.text("Language"), selection: $language) {
                    ForEach(AppLanguage.allCases) { Text($0.name).tag($0.rawValue) }.id(language)
                }.labelsHidden().frame(width: 164, alignment: .trailing)
            }
            HStack {
                Text(L10n.text("Expenses"))
                Spacer(minLength: 24)
                Toggle("", isOn: $expensesEnabled)
                    .labelsHidden().toggleStyle(.switch).fixedSize()
                    .accessibilityLabel(L10n.text("Expenses"))
                    .frame(width: 164, alignment: .trailing)
            }
            HStack {
                Text(L10n.text("Appearance"))
                Spacer(minLength: 24)
                Picker(L10n.text("Appearance"), selection: $appearance) {
                    Text(L10n.text("Dark")).tag("dark")
                    Text(L10n.text("Light")).tag("light")
                }.labelsHidden().frame(width: 164, alignment: .trailing)
            }
            Divider()
            HStack {
                Text(L10n.text("Home currency"))
                Spacer(minLength: 24)
                Picker(L10n.text("Home currency"), selection: homeSelection) {
                    Text(L10n.text("Automatic")).tag("")
                    ForEach(EntryCurrency.allCases) { Text($0.rawValue).tag($0.rawValue) }
                }.labelsHidden().frame(width: 164, alignment: .trailing)
            }
            HStack {
                Text(L10n.text("Reference currency"))
                Spacer(minLength: 24)
                Picker(L10n.text("Reference currency"), selection: referenceSelection) {
                    Text(L10n.text("Automatic")).tag("")
                    ForEach(EntryCurrency.allCases) { Text($0.rawValue).tag($0.rawValue) }
                }.labelsHidden().frame(width: 164, alignment: .trailing)
            }
        }.padding(28).frame(width: 480)
    }
}

struct AuthorLinksView: View {
    var body: some View {
        HStack(spacing: 16) {
            Link("Telegram", destination: URL(string: "https://t.me/notragic")!)
                .help("@notragic")
            Link("Instagram", destination: URL(string: "https://www.instagram.com/notragic_/")!)
                .help("@notragic_")
        }.font(.caption)
    }
}
