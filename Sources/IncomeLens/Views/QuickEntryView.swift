import AppKit
import SwiftUI

struct QuickEntryView: View {
    @Environment(\.colorScheme) private var colorScheme
    @EnvironmentObject private var store: LedgerStore
    @AppStorage("appLanguage") private var language = "system"
    @AppStorage("expensesEnabled") private var expensesEnabled = false
    @AppStorage("homeCurrency") private var homeRaw = ""
    @AppStorage("incomeCurrency") private var incomeRaw = ""
    @AppStorage("quoteCurrency") private var quoteRaw = ""
    @State private var kind: EntryKind = .income
    @State private var currency: EntryCurrency = CurrencyPreferences.income
    @State private var amountText = ""
    @State private var title = ""
    @State private var showsDetails = false
    @State private var showsConfirmation = false
    @FocusState private var amountIsFocused: Bool

    var body: some View {
        let _ = (language, homeRaw, incomeRaw, quoteRaw)
        VStack(spacing: 20) {
            if expensesEnabled {
                Picker(L10n.text("Entry type"), selection: $kind) {
                    Text(L10n.text("Income")).tag(EntryKind.income)
                    Text(L10n.text("Expense")).tag(EntryKind.expense)
                }.labelsHidden().pickerStyle(.segmented).frame(width: 230)
            }
            amountField
            Picker(L10n.text("Currency"), selection: $currency) {
                ForEach(CurrencyPreferences.inputCurrencies) { Text($0.rawValue).tag($0) }
            }.labelsHidden().pickerStyle(.segmented).frame(width: 126)
            details
            Button(action: save) {
                Text(L10n.text(showsConfirmation ? "Saved" : kind == .expense ? "Save expense" : "Save income"))
                    .frame(minWidth: 170)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
            .tint(kind == .expense ? .accentColor : .green)
            .keyboardShortcut(.return, modifiers: .command).disabled(!canSave || showsConfirmation)
            Text(rateCaption).font(.caption).foregroundStyle(.tertiary)
        }
        .frame(maxWidth: 620)
        .onAppear { applyMode(); amountIsFocused = true }
        .onChange(of: kind) { _, _ in applyMode(); amountIsFocused = true }
        .onChange(of: expensesEnabled) { _, enabled in if !enabled { kind = .income }; applyMode() }
        .onChange(of: language) { _, _ in applyMode() }
        .onChange(of: homeRaw) { _, _ in applyMode() }
        .onChange(of: incomeRaw) { _, _ in applyMode() }
        .onChange(of: quoteRaw) { _, _ in applyMode() }
        .onChange(of: amountText) { _, value in let sanitized = AmountInput.sanitize(value); if sanitized != value { amountText = sanitized } }
    }
    private var amountField: some View {
        GeometryReader { geometry in
            ZStack {
                // The placeholder stays below the native field editor. The centered
                // caret is drawn over it, rather than showing through translucent ink.
                Text("0")
                    .font(.system(size: 72, weight: .semibold, design: .rounded))
                    .foregroundColor(colorScheme == .light ? Color(white: 0.50) : Color(white: 0.60))
                    .opacity(amountText.isEmpty ? 1 : 0)
                    .allowsHitTesting(false)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                TextField("", text: $amountText)
                    .font(.system(size: 72, weight: .semibold, design: .rounded))
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.center)
                    .foregroundColor(colorScheme == .light ? Color(white: 0.25) : .primary)
                    .environment(\.layoutDirection, .leftToRight)
                    .focused($amountIsFocused).onSubmit(save).frame(width: amountWidth)
                    .accessibilityLabel(L10n.text("Amount"))
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                Text(currency.symbol).font(.system(size: 38, weight: .medium, design: .rounded))
                    .foregroundStyle(.tertiary).fixedSize()
                    .position(x: geometry.size.width / 2 + amountWidth / 2 + symbolOffset, y: geometry.size.height / 2 + 3)
            }
        }.frame(height: 88).frame(maxWidth: .infinity).padding(.vertical, 4)
    }
    @ViewBuilder private var details: some View {
        if showsDetails {
            TextField(L10n.text("Title (optional)"), text: $title)
                .textFieldStyle(.roundedBorder).frame(maxWidth: 390).onSubmit(save)
                .transition(.opacity.combined(with: .move(edge: .top)))
            Button(L10n.text("Hide title"), systemImage: "chevron.up") {
                withAnimation(.easeInOut(duration: 0.16)) { showsDetails = false }; amountIsFocused = true
            }.buttonStyle(.plain).font(.caption).foregroundStyle(.secondary)
        } else {
            Button(L10n.text("Add a title"), systemImage: "plus") {
                withAnimation(.easeInOut(duration: 0.16)) { showsDetails = true }
            }.buttonStyle(.plain).font(.callout).foregroundStyle(.secondary)
        }
    }
    private var amountWidth: CGFloat {
        let text = amountText.isEmpty ? "0" : amountText
        return min(max((text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 72, weight: .semibold)]).width + 8, 48), 430)
    }
    private var symbolOffset: CGFloat {
        let width = (currency.symbol as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 38, weight: .medium)]).width
        return max(24, width / 2 + 8)
    }
    private var rateCaption: String {
        let source = CurrencyPreferences.reference, target = CurrencyPreferences.home
        guard let rate = store.exchangeRate.rate(from: source, to: target) else { return "\(source.symbol)1 = — \(target.symbol)" }
        return "\(source.symbol)1 = \(MoneyText.rate(rate)) \(target.symbol)"
    }
    private var canSave: Bool { AmountInput.parse(amountText) != nil && store.exchangeRate.rate(from: currency, to: .rub) != nil }
    private func applyMode() { currency = kind == .expense ? CurrencyPreferences.home : CurrencyPreferences.income }
    private func save() {
        guard !showsConfirmation, let amount = AmountInput.parse(amountText),
              store.addEntry(title: title.trimmingCharacters(in: .whitespacesAndNewlines), amount: amount, currency: currency, kind: kind) else { return }
        amountText = ""; title = ""; showsConfirmation = true; amountIsFocused = true
        Task { try? await Task.sleep(for: .seconds(1.1)); showsConfirmation = false }
    }
}
