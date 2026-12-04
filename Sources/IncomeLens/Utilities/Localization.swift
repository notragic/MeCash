import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case system, en, ru, zh = "zh-Hans", es, hi, ar, pt, fr, de, ja
    var id: String { rawValue }
    var name: String {
        switch self {
        case .system: L10n.text("System language")
        case .en: "English"
        case .ru: "Русский"
        case .zh: "简体中文"
        case .es: "Español"
        case .hi: "हिन्दी"
        case .ar: "العربية"
        case .pt: "Português"
        case .fr: "Français"
        case .de: "Deutsch"
        case .ja: "日本語"
        }
    }
    static func resolve(_ value: String, preferred: [String] = Locale.preferredLanguages) -> AppLanguage {
        if let explicit = AppLanguage(rawValue: value), explicit != .system { return explicit }
        for language in preferred {
            if language.hasPrefix("zh") { return .zh }
            if let match = allCases.first(where: { $0 != .system && language.split(separator: "-").first.map(String.init) == $0.rawValue }) { return match }
        }
        return .en
    }
}

enum L10n {
    static let bundle: Bundle = Bundle.main.url(forResource: "MeCash_MeCash", withExtension: "bundle").flatMap(Bundle.init(url:)) ?? .module
    static var language: AppLanguage { AppLanguage.resolve(UserDefaults.standard.string(forKey: "appLanguage") ?? "system") }
    static var locale: Locale { Locale(identifier: language.rawValue) }
    static var isRightToLeft: Bool { language == .ar }
    static func text(_ key: String, language: AppLanguage? = nil) -> String {
        let code = (language ?? self.language).rawValue
        guard let path = bundle.path(forResource: code.lowercased(), ofType: "lproj"), let bundle = Bundle(path: path) else { return key }
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }
    static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: text(key), locale: locale, arguments: arguments)
    }
}
