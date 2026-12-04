import Foundation

struct ExchangeRateSnapshot: Codable, Equatable {
    /// RUB per one unit. RUB is only an internal pivot; any supported pair can be displayed.
    var rates: [String: Double]
    var updatedAt: Date
    var fetchedAt: Date?
    static let empty = ExchangeRateSnapshot(rates: ["RUB": 1], updatedAt: .distantPast)
    init(rates: [String: Double], updatedAt: Date, fetchedAt: Date? = nil) {
        self.rates = rates.filter { $0.value.isFinite && $0.value > 0 }
        self.rates["RUB"] = 1
        self.updatedAt = updatedAt; self.fetchedAt = fetchedAt
    }
    func rate(from: EntryCurrency, to: EntryCurrency) -> Double? {
        if from == to { return 1 }
        guard let source = rates[from.rawValue], let target = rates[to.rawValue], source > 0, target > 0 else { return nil }
        return source / target
    }
    private enum CodingKeys: String, CodingKey { case rates, updatedAt, fetchedAt, rublesPerDollar }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        var rates = try c.decodeIfPresent([String: Double].self, forKey: .rates) ?? [:]
        if let usd = try c.decodeIfPresent(Double.self, forKey: .rublesPerDollar) { rates["USD"] = usd }
        let date = try c.decode(Date.self, forKey: .updatedAt)
        self.init(rates: date == .distantPast ? ["RUB": 1] : rates, updatedAt: date, fetchedAt: try c.decodeIfPresent(Date.self, forKey: .fetchedAt))
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(rates, forKey: .rates)
        try c.encode(updatedAt, forKey: .updatedAt)
        try c.encodeIfPresent(fetchedAt, forKey: .fetchedAt)
        try c.encodeIfPresent(rates["USD"], forKey: .rublesPerDollar)
    }
}

enum ExchangeRateService {
    static let endpoint = URL(string: "https://www.cbr.ru/scripts/XML_daily.asp")!
    static func fetch() async throws -> ExchangeRateSnapshot {
        var request = URLRequest(url: endpoint)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 15
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else { throw URLError(.badServerResponse) }
        return try parse(data)
    }
    static func parse(_ data: Data) throws -> ExchangeRateSnapshot {
        let reader = CBRXMLReader()
        let parser = XMLParser(data: data)
        parser.shouldResolveExternalEntities = false
        parser.delegate = reader
        guard parser.parse(), let date = reader.rateDate, !reader.rates.isEmpty else { throw parser.parserError ?? URLError(.cannotParseResponse) }
        return ExchangeRateSnapshot(rates: reader.rates, updatedAt: date, fetchedAt: .now)
    }
}

private final class CBRXMLReader: NSObject, XMLParserDelegate {
    var rates: [String: Double] = [:]
    var rateDate: Date?
    private var code = "", text = ""
    private var nominal: Double?, value: Double?
    func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?, attributes: [String: String] = [:]) {
        text = ""
        if name == "ValCurs", let string = attributes["Date"] {
            let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.timeZone = TimeZone(secondsFromGMT: 0); f.dateFormat = "dd.MM.yyyy"; f.isLenient = false
            rateDate = f.date(from: string)
        }
        if name == "Valute" { code = ""; nominal = nil; value = nil }
    }
    func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }
    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        let s = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
        switch name {
        case "CharCode": code = s
        case "Nominal": nominal = Double(s)
        case "Value": value = Double(s)
        case "Valute":
            if let n = nominal, let v = value, n.isFinite, n > 0, v.isFinite, v > 0, EntryCurrency(rawValue: code) != nil { rates[code] = v / n }
        default: break
        }
    }
}
