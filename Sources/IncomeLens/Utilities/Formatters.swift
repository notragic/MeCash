import Foundation
import SwiftUI

enum MoneyText {
    static func amount(_ value: Double, currency: EntryCurrency = EntryCurrency.home) -> String {
        value.formatted(.currency(code: currency.rawValue).locale(L10n.locale).precision(.fractionLength(0...currency.fractionDigits)))
    }
    static func rate(_ value: Double) -> String { value.formatted(.number.locale(L10n.locale).precision(.fractionLength(2))) }
}
enum AmountInput {
    static func sanitize(_ value: String) -> String {
        var output = "", hasSeparator = false
        for character in value {
            if let digit = character.wholeNumberValue, (0...9).contains(digit) { output += String(digit) }
            else if [".", ",", "٫"].contains(String(character)), !hasSeparator { output += "."; hasSeparator = true }
        }
        return String(output.prefix(14))
    }
    static func parse(_ value: String) -> Double? {
        guard let result = Double(sanitize(value)), result.isFinite, result > 0 else { return nil }
        return result
    }
}
extension Date {
    var startOfMonth: Date { Calendar.current.dateInterval(of: .month, for: self)?.start ?? self }
    var shortDayMonth: String { formatted(.dateTime.locale(L10n.locale).day().month(.abbreviated)) }
}
