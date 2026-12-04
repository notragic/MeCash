import SwiftUI

struct HistoryView: View {
    @AppStorage("appLanguage") private var language = "system"
    @EnvironmentObject private var store: LedgerStore
    @State private var filter: HistoryFilter = .all

    private var filteredEntries: [LedgerEntry] {
        switch filter {
        case .all:
            store.entries
        case .income:
            store.entries.filter { $0.kind == .income }
        case .expense:
            store.entries.filter { $0.kind == .expense }
        }
    }

    private var groups: [(date: Date, entries: [LedgerEntry])] {
        Dictionary(grouping: filteredEntries) { Calendar.current.startOfDay(for: $0.date) }
            .map { (date: $0.key, entries: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        let _ = (language)
        VStack(spacing: 18) {
            VStack(spacing: 14) {
                Text(L10n.text("History"))
                    .font(.largeTitle.weight(.semibold))

                Picker(L10n.text("Filter"), selection: $filter) {
                    ForEach(HistoryFilter.allCases) { item in
                        Text(item.title).tag(item)
                    }.id(language)
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(width: 310)
            }
            .padding(.top, 22)

            if groups.isEmpty {
                ContentUnavailableView(
                    emptyTitle,
                    systemImage: "clock",
                    description: Text(L10n.text("New entries will appear here automatically."))
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(groups, id: \.date) { group in
                        Section(dayTitle(group.date)) {
                            ForEach(group.entries) { entry in
                                EntryRow(entry: entry)
                                    .contextMenu {
                                        Button(L10n.text("Delete"), systemImage: "trash", role: .destructive) {
                                            store.deleteEntry(entry)
                                        }
                                    }
                            }
                        }
                    }
                }
                .listStyle(.inset)
            }
        }
        .frame(maxWidth: 780)
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity)
        .navigationTitle(L10n.text("History"))
    }

    private var emptyTitle: String {
        switch filter {
        case .all: L10n.text("No entries yet")
        case .income: L10n.text("No income yet")
        case .expense: L10n.text("No expenses yet")
        }
    }

    private func dayTitle(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return L10n.text("Today") }
        if Calendar.current.isDateInYesterday(date) { return L10n.text("Yesterday") }
        return date.formatted(.dateTime.locale(L10n.locale).day().month(.wide).year())
    }
}

private enum HistoryFilter: String, CaseIterable, Identifiable {
    case all
    case income
    case expense

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: L10n.text("All")
        case .income: L10n.text("Income")
        case .expense: L10n.text("Expenses")
        }
    }
}
