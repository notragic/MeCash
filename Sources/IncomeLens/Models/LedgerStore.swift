import Foundation

@MainActor
final class LedgerStore: ObservableObject {
    @Published private(set) var entries: [LedgerEntry] = []
    @Published private(set) var exchangeRate = ExchangeRateSnapshot.empty
    @Published private(set) var isRefreshingRate = false
    @Published private(set) var rateFailed = false
    @Published private(set) var storageIssue: String?
    let folder: URL
    private var ledgerIsReadable = true
    private let fileURL: URL
    private let fetchRates: () async throws -> ExchangeRateSnapshot

    init(dataDirectory: URL? = nil, autoRefresh: Bool = true,
         fetchRates: @escaping () async throws -> ExchangeRateSnapshot = { try await ExchangeRateService.fetch() }) {
        let env = ProcessInfo.processInfo.environment["MECASH_DATA_DIR"].flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0, isDirectory: true) }
        let support = dataDirectory ?? env ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        folder = support.appendingPathComponent("MeCash", isDirectory: true)
        fileURL = folder.appendingPathComponent("ledger.json")
        self.fetchRates = fetchRates
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            if dataDirectory == nil, env == nil, !FileManager.default.fileExists(atPath: fileURL.path) {
                let legacy = support.appendingPathComponent("IncomeLens/ledger.json")
                if FileManager.default.fileExists(atPath: legacy.path) { try FileManager.default.copyItem(at: legacy, to: fileURL) }
            }
        } catch { ledgerIsReadable = false; storageIssue = "Cannot open the data folder. Your files have not been changed." }
        reload()
        if autoRefresh { Task { await refreshExchangeRate() } }
    }
    func reload() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let snapshot = try JSONDecoder().decode(LedgerSnapshot.self, from: Data(contentsOf: fileURL))
            entries = snapshot.entries.sorted { $0.date > $1.date }
            exchangeRate = snapshot.exchangeRate ?? .empty
            ledgerIsReadable = true; storageIssue = nil
        } catch {
            ledgerIsReadable = false
            storageIssue = "Cannot read ledger.json. The original file is preserved. Restore a backup before adding entries."
        }
    }
    @discardableResult
    func addEntry(title: String, amount: Double, currency: EntryCurrency, kind: EntryKind) -> Bool {
        guard amount.isFinite, amount > 0, let rate = exchangeRate.rate(from: currency, to: .rub) else { return false }
        let rubles = amount * rate
        guard rubles.isFinite else { return false }
        let entry = LedgerEntry(title: title, amount: amount, currency: currency, rubleAmount: rubles, exchangeRate: rate, kind: kind)
        let next = ([entry] + entries).sorted { $0.date > $1.date }
        guard persist(entries: next, rate: exchangeRate) else { return false }
        entries = next; return true
    }
    func deleteEntry(_ entry: LedgerEntry) {
        let next = entries.filter { $0.id != entry.id }
        if persist(entries: next, rate: exchangeRate) { entries = next }
    }
    /// Original amounts and stored RUB valuations are never rewritten by rate refreshes.
    func converted(_ entry: LedgerEntry, to currency: EntryCurrency) -> Double? {
        if entry.currency == currency { return entry.amount }
        guard let rate = exchangeRate.rate(from: .rub, to: currency) else { return nil }
        return entry.rubleAmount * rate
    }
    func refreshExchangeRate(force: Bool = true) async {
        guard !isRefreshingRate else { return }
        if !force, let fetched = exchangeRate.fetchedAt, Date.now.timeIntervalSince(fetched) < 900 { return }
        isRefreshingRate = true
        defer { isRefreshingRate = false }
        do {
            let rate = try await fetchRates()
            exchangeRate = rate; rateFailed = false
            _ = persist(entries: entries, rate: rate)
        } catch { rateFailed = true }
    }
    private func persist(entries: [LedgerEntry], rate: ExchangeRateSnapshot) -> Bool {
        guard ledgerIsReadable else { return false }
        do {
            let data = try JSONEncoder().encode(LedgerSnapshot(entries: entries, exchangeRate: rate))
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try Data(contentsOf: fileURL).write(to: fileURL.appendingPathExtension("backup"), options: .atomic)
            }
            try data.write(to: fileURL, options: .atomic)
            storageIssue = nil; return true
        } catch {
            storageIssue = "Could not save. Your input has been kept. Check folder permissions and free space."
            return false
        }
    }
}
private struct LedgerSnapshot: Codable {
    var entries: [LedgerEntry]
    var exchangeRate: ExchangeRateSnapshot?
}
