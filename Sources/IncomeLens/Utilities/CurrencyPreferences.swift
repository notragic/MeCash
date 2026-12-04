import Foundation

struct CurrencyProfile: Equatable {
    var home: EntryCurrency
    var reference: EntryCurrency
    var income: EntryCurrency
    static func forLanguage(_ language: AppLanguage) -> Self {
        switch language {
        case .ru: .init(home: .rub, reference: .usd, income: .usd)
        case .zh: .init(home: .cny, reference: .usd, income: .cny)
        case .hi: .init(home: .inr, reference: .usd, income: .inr)
        case .ar: .init(home: .aed, reference: .usd, income: .aed)
        case .pt: .init(home: .brl, reference: .usd, income: .brl)
        case .ja: .init(home: .jpy, reference: .usd, income: .jpy)
        case .es, .fr, .de: .init(home: .eur, reference: .usd, income: .eur)
        case .en, .system: .init(home: .usd, reference: .eur, income: .usd)
        }
    }
}

enum CurrencyPreferences {
    static var profile: CurrencyProfile { .forLanguage(L10n.language) }
    static var home: EntryCurrency {
        EntryCurrency(rawValue: UserDefaults.standard.string(forKey: "homeCurrency") ?? "") ?? profile.home
    }
    static var reference: EntryCurrency {
        let requested = EntryCurrency(rawValue: UserDefaults.standard.string(forKey: "quoteCurrency") ?? "") ?? profile.reference
        return requested == home ? (home == .usd ? .eur : .usd) : requested
    }
    static var inputCurrencies: [EntryCurrency] {
        // Two short segments, as in the installed app; the pair is changed only in Settings.
        if home == .usd || reference == .usd { return [.usd, home == .usd ? reference : home] }
        return [home, reference]
    }
    static var income: EntryCurrency {
        let requested = EntryCurrency(rawValue: UserDefaults.standard.string(forKey: "incomeCurrency") ?? "") ?? profile.income
        return inputCurrencies.contains(requested) ? requested : home
    }
}
