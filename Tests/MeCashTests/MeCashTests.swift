import Foundation
import Testing
@testable import MeCash

@Suite @MainActor struct MeCashTests {
    private func directory() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }
    private var rates: ExchangeRateSnapshot { ExchangeRateSnapshot(rates: ["USD": 90, "EUR": 100, "JPY": 0.6], updatedAt: .now, fetchedAt: .now) }
    @Test func parsesNominalAndRejectsBadRates() throws {
        let xml = """
        <ValCurs Date="04.12.2026"><Valute><CharCode>USD</CharCode><Nominal>1</Nominal><Value>90,00</Value></Valute><Valute><CharCode>JPY</CharCode><Nominal>100</Nominal><Value>60,00</Value></Valute><Valute><CharCode>EUR</CharCode><Nominal>0</Nominal><Value>100,00</Value></Valute></ValCurs>
        """
        let rate = try ExchangeRateService.parse(Data(xml.utf8))
        #expect(rate.rates["JPY"] == 0.6)
        #expect(rate.rates["EUR"] == nil)
        #expect(rate.rate(from: .usd, to: .jpy) == 150)
        #expect(throws: (any Error).self) { try ExchangeRateService.parse(Data("<ValCurs/>".utf8)) }
    }
    @Test func loadsLegacyDollarSnapshot() throws {
        let old = Data(#"{"rublesPerDollar":90,"updatedAt":800000000}"#.utf8)
        let rate = try JSONDecoder().decode(ExchangeRateSnapshot.self, from: old)
        #expect(rate.rate(from: .usd, to: .rub) == 90)
        #expect(rate.rate(from: .eur, to: .rub) == nil)
    }
    @Test func corruptLedgerSurvivesRefreshAndAdd() async throws {
        let folder = try directory(); defer { try? FileManager.default.removeItem(at: folder) }
        let data = folder.appendingPathComponent("MeCash")
        try FileManager.default.createDirectory(at: data, withIntermediateDirectories: true)
        let file = data.appendingPathComponent("ledger.json"), broken = Data("{broken but valuable".utf8)
        try broken.write(to: file)
        let fresh = rates
        let store = LedgerStore(dataDirectory: folder, autoRefresh: false, fetchRates: { fresh })
        await store.refreshExchangeRate()
        #expect(!store.addEntry(title: "demo", amount: 10, currency: .usd, kind: .income))
        #expect(try Data(contentsOf: file) == broken)
        #expect(store.storageIssue != nil)
    }
    @Test func failedSaveDoesNotClaimSuccess() throws {
        let folder = try directory(); defer { try? FileManager.default.removeItem(at: folder) }
        let store = LedgerStore(dataDirectory: folder, autoRefresh: false)
        let target = folder.appendingPathComponent("MeCash/ledger.json")
        try FileManager.default.createDirectory(at: target, withIntermediateDirectories: false)
        #expect(!store.addEntry(title: "preserve input", amount: 12, currency: .rub, kind: .income))
        #expect(store.entries.isEmpty)
        #expect(store.storageIssue != nil)
    }
    @Test func preservesLegacyAmounts() async throws {
        let folder = try directory(); defer { try? FileManager.default.removeItem(at: folder) }
        let data = folder.appendingPathComponent("MeCash")
        try FileManager.default.createDirectory(at: data, withIntermediateDirectories: true)
        let entry = LedgerEntry(title: "Synthetic old entry", amount: 10, currency: .usd, rubleAmount: 850, exchangeRate: 85, kind: .income)
        let file = data.appendingPathComponent("ledger.json")
        let original = try JSONSerialization.data(withJSONObject: ["entries": JSONSerialization.jsonObject(with: JSONEncoder().encode([entry]))])
        try original.write(to: file)
        let fresh = rates
        let store = LedgerStore(dataDirectory: folder, autoRefresh: false, fetchRates: { fresh })
        await store.refreshExchangeRate()
        #expect(store.entries == [entry])
        #expect(store.converted(entry, to: .usd) == 10)
        #expect(store.converted(entry, to: .eur) == 8.5)
        #expect(try Data(contentsOf: file.appendingPathExtension("backup")) == original)
        #expect(store.addEntry(title: "New", amount: 12, currency: .eur, kind: .expense))
        let reloaded = LedgerStore(dataDirectory: folder, autoRefresh: false)
        #expect(reloaded.entries.count == 2)
        #expect(reloaded.entries.contains(entry))
    }
    @Test func multilingualAmountInput() {
        #expect(AmountInput.parse("١٢٣٫٤٥") == 123.45)
        #expect(AmountInput.parse("１２３,４５") == 123.45)
        #expect(AmountInput.parse("१२३.४५") == 123.45)
        #expect(AmountInput.parse("0") == nil)
        #expect(AmountInput.sanitize("12.3.4xyz") == "12.34")
    }
    @Test func resolvesLanguageAndChineseVariants() {
        #expect(AppLanguage.resolve("system", preferred: ["zh-TW"]) == .zh)
        #expect(AppLanguage.resolve("system", preferred: ["pt-BR"]) == .pt)
        #expect(AppLanguage.resolve("system", preferred: ["xx"]) == .en)
        #expect(AppLanguage.resolve("ru", preferred: ["en"]) == .ru)
    }
    @Test func translationsAreCompleteAndActuallyResolve() throws {
        let english = try #require(L10n.bundle.path(forResource: "en", ofType: "lproj"))
        let reference = try NSDictionary(contentsOf: URL(fileURLWithPath: english).appendingPathComponent("Localizable.strings"), error: ())
        for language in AppLanguage.allCases where language != .system {
            let path = try #require(L10n.bundle.path(forResource: language.rawValue.lowercased(), ofType: "lproj"))
            let strings = try NSDictionary(contentsOf: URL(fileURLWithPath: path).appendingPathComponent("Localizable.strings"), error: ())
            #expect(Set(strings.allKeys.compactMap { $0 as? String }) == Set(reference.allKeys.compactMap { $0 as? String }))
        }
        #expect(L10n.text("Settings", language: .ru) == "Настройки")
        #expect(L10n.text("Settings", language: .zh) == "设置")
        #expect(L10n.text("Settings", language: .ar) == "الإعدادات")
    }
    @Test func missingRatesAreNeverInvented() throws {
        let oldFallback = try JSONEncoder().encode(ExchangeRateSnapshot(rates: ["USD": 90], updatedAt: .distantPast))
        let rate = try JSONDecoder().decode(ExchangeRateSnapshot.self, from: oldFallback)
        #expect(rate.rate(from: .usd, to: .rub) == nil)
        #expect(rate.rate(from: .usd, to: .usd) == 1)
    }

    @Test func languageCurrencyDefaultsMatchTheMinimalInterface() {
        #expect(CurrencyProfile.forLanguage(.en) == .init(home: .usd, reference: .eur, income: .usd))
        #expect(CurrencyProfile.forLanguage(.ru) == .init(home: .rub, reference: .usd, income: .usd))
        #expect(CurrencyProfile.forLanguage(.zh).home == .cny)
        #expect(CurrencyProfile.forLanguage(.ja).home == .jpy)
        for language in AppLanguage.allCases where language != .system {
            let profile = CurrencyProfile.forLanguage(language)
            #expect(profile.home != profile.reference)
            #expect([profile.home, profile.reference].contains(profile.income))
            if language != .en { #expect(profile.reference == .usd) }
        }
    }

}
