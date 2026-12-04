import SwiftUI

struct EntryRow: View {
    @AppStorage("appLanguage") private var language = "system"
    @EnvironmentObject private var store: LedgerStore
    @AppStorage("homeCurrency") private var home = ""
    let entry: LedgerEntry

    var body: some View {
        let _ = (language, home)
        HStack(spacing: 12) {
            Image(systemName: entry.kind.systemImage)
                .foregroundStyle(.secondary)
                .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 3) {
                Text(entry.title.isEmpty ? entry.kind.title : entry.title)
                    .font(.body.weight(.medium))

                Text(metadata)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(entry.kind == .income ? "+" : "−")\(MoneyText.amount(entry.amount, currency: entry.currency))")
                    .font(.system(.body, design: .rounded, weight: .semibold))
                    .foregroundStyle(entry.kind == .income ? .green : .red)

                if entry.currency != EntryCurrency.home, let amount = store.converted(entry, to: EntryCurrency.home) {
                    Text("≈ \(MoneyText.amount(amount))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 10)
    }

    private var metadata: String {
        var parts: [String] = []
        parts.append(entry.date.formatted(.dateTime.locale(L10n.locale).hour().minute()))
        return parts.joined(separator: " · ")
    }
}
