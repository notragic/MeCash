import Foundation

struct LedgerEntry: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var amount: Double
    var currency: EntryCurrency
    var rubleAmount: Double
    var exchangeRate: Double
    var kind: EntryKind
    var date: Date
    var note: String

    init(id: UUID = UUID(), title: String, amount: Double, currency: EntryCurrency = .usd,
         rubleAmount: Double? = nil, exchangeRate: Double = 1, kind: EntryKind, date: Date = .now,
         note: String = "") {
        self.id = id; self.title = title; self.amount = amount; self.currency = currency
        self.exchangeRate = exchangeRate
        self.rubleAmount = rubleAmount ?? (currency == .rub ? amount : amount * exchangeRate)
        self.kind = kind; self.date = date; self.note = note
    }
    var signedAmount: Double { kind == .income ? amount : -amount }
    var signedRubleAmount: Double { kind == .income ? rubleAmount : -rubleAmount }
    private enum CodingKeys: String, CodingKey {
        case id, title, amount, currency, rubleAmount, exchangeRate, kind, date, note
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        amount = try c.decode(Double.self, forKey: .amount)
        currency = try c.decodeIfPresent(EntryCurrency.self, forKey: .currency) ?? .usd
        exchangeRate = try c.decodeIfPresent(Double.self, forKey: .exchangeRate) ?? 1
        rubleAmount = try c.decodeIfPresent(Double.self, forKey: .rubleAmount) ?? (currency == .rub ? amount : amount * exchangeRate)
        kind = try c.decode(EntryKind.self, forKey: .kind)
        date = try c.decode(Date.self, forKey: .date)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        guard amount.isFinite, amount > 0, rubleAmount.isFinite, rubleAmount >= 0,
              exchangeRate.isFinite, exchangeRate > 0 else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Invalid monetary values"))
        }
    }
}

enum EntryCurrency: String, CaseIterable, Identifiable, Codable {
    case usd = "USD", eur = "EUR", rub = "RUB", gbp = "GBP", cny = "CNY", inr = "INR"
    case brl = "BRL", jpy = "JPY", aud = "AUD", cad = "CAD", chf = "CHF", krw = "KRW"
    case kzt = "KZT", `try` = "TRY", aed = "AED"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .usd: "$"; case .eur: "€"; case .rub: "₽"; case .gbp: "£"; case .cny: "¥"
        case .inr: "₹"; case .brl: "R$"; case .jpy: "¥"; case .aud: "A$"; case .cad: "C$"
        case .chf: "CHF"; case .krw: "₩"; case .kzt: "₸"; case .try: "₺"; case .aed: "AED"
        }
    }
    var fractionDigits: Int { self == .jpy || self == .krw ? 0 : 2 }
    var displayName: String { "\(rawValue) — \(L10n.locale.localizedString(forCurrencyCode: rawValue) ?? rawValue)" }
    static var home: EntryCurrency { CurrencyPreferences.home }
}

enum EntryKind: String, CaseIterable, Identifiable, Codable {
    case income, expense
    var id: String { rawValue }
    var title: String { L10n.text(self == .income ? "Income" : "Expense") }
    var systemImage: String { self == .income ? "plus.circle.fill" : "minus.circle.fill" }
}
