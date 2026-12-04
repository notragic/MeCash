import Charts
import SwiftUI

struct AnalyticsView: View {
    @AppStorage("appLanguage") private var language = "system"
    @EnvironmentObject private var store: LedgerStore
    @AppStorage("homeCurrency") private var home = ""
    @AppStorage("expensesEnabled") private var expensesEnabled = false

    @State private var selectedMonth = Date.now.startOfMonth
    @State private var page = 0
    @State private var cashFlowSelection: CashFlowSelection?
    @State private var pulseSelection: PulseSelection?

    private let calendar = Calendar.current
    private let pageCount = 2

    private var monthEntries: [LedgerEntry] {
        guard let nextMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) else { return [] }
        return store.entries.filter { $0.date >= selectedMonth && $0.date < nextMonth }
    }

    private var analyticsEntries: [LedgerEntry] {
        expensesEnabled ? monthEntries : monthEntries.filter { $0.kind == .income }
    }

    private var income: Double {
        monthEntries.filter { $0.kind == .income }.reduce(0) { $0 + (store.converted($1, to: EntryCurrency.home) ?? 0) }
    }

    private var expense: Double {
        monthEntries.filter { $0.kind == .expense }.reduce(0) { $0 + (store.converted($1, to: EntryCurrency.home) ?? 0) }
    }

    private var dailyPoints: [DailyPoint] {
        let grouped = Dictionary(grouping: analyticsEntries) { calendar.startOfDay(for: $0.date) }
        return grouped.map { date, entries in
            DailyPoint(
                date: date,
                income: entries.filter { $0.kind == .income }.reduce(0) { $0 + (store.converted($1, to: EntryCurrency.home) ?? 0) },
                expense: entries.filter { $0.kind == .expense }.reduce(0) { $0 + (store.converted($1, to: EntryCurrency.home) ?? 0) }
            )
        }
        .sorted { $0.date < $1.date }
    }

    private var hustlePoints: [HustlePoint] {
        dailyPoints.map { point in
            HustlePoint(
                date: point.date,
                value: expensesEnabled ? point.income - point.expense : point.income
            )
        }
    }

    private var chartAxisDates: [Date] {
        let dates = dailyPoints.map(\.date)
        guard dates.count > 1 else { return dates }
        let step = max(1, Int(ceil(Double(dates.count - 1) / 6)))
        var result = stride(from: 0, to: dates.count, by: step).map { dates[$0] }
        if let last = dates.last, result.last != last { result.append(last) }
        return result
    }

    var body: some View {
        let _ = (language, home, expensesEnabled)
        ScrollView {
            VStack(spacing: 28) {
                monthPicker
                if analyticsEntries.contains(where: { store.converted($0, to: EntryCurrency.home) == nil }) {
                    ContentUnavailableView(L10n.text("Rate unavailable"), systemImage: "arrow.triangle.2.circlepath", description: Text(L10n.text("Connect to the internet to convert these entries.")))
                } else {
                    summary
                    Text(L10n.format("Totals in %@ · latest available rate", EntryCurrency.home.rawValue)).font(.caption).foregroundStyle(.secondary)
                    carousel
                }
            }
            .frame(maxWidth: 880)
            .padding(.horizontal, 34)
            .padding(.vertical, 26)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(L10n.text("Statistics"))
        .onChange(of: selectedMonth) { _, _ in resetSelections() }
        .onChange(of: expensesEnabled) { _, _ in resetSelections() }
        .onChange(of: home) { _, _ in resetSelections() }
    }

    private var monthPicker: some View {
        HStack(spacing: 20) {
            Button { moveMonth(by: -1) } label: {
                Image(systemName: "chevron.left").frame(width: 28, height: 28)
            }
            .buttonStyle(.borderless)
            .help(L10n.text("Previous month"))

            VStack(spacing: 3) {
                Text(selectedMonth.formatted(.dateTime.locale(L10n.locale).month(.wide)))
                    .font(.largeTitle.weight(.semibold))
                Text(selectedMonth.formatted(.dateTime.locale(L10n.locale).year()))
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 210)

            Button { moveMonth(by: 1) } label: {
                Image(systemName: "chevron.right").frame(width: 28, height: 28)
            }
            .buttonStyle(.borderless)
            .disabled(isCurrentMonth)
            .help(L10n.text("Next month"))
        }
    }

    private var summary: some View {
        HStack(spacing: 0) {
            StatisticsSummaryItem(title: L10n.text("Income"), value: MoneyText.amount(income), color: AppPalette.money)
            if expensesEnabled {
                Divider().padding(.vertical, 4)
                StatisticsSummaryItem(title: L10n.text("Expense"), value: MoneyText.amount(expense), color: AppPalette.moneySecondary)
            }
        }
        .frame(height: 62)
    }

    private var carousel: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                carouselButton(systemImage: "chevron.left") { changePage(by: -1) }

                Group {
                    if page == 0 { cashFlowPage } else { pulsePage }
                }
                .id(page)
                .transition(.opacity.combined(with: .scale(scale: 0.985)))
                .frame(maxWidth: .infinity)

                carouselButton(systemImage: "chevron.right") { changePage(by: 1) }
            }

            HStack(spacing: 7) {
                ForEach(0..<pageCount, id: \.self) { index in
                    Circle()
                        .fill(index == page ? Color.primary : Color.secondary.opacity(0.25))
                        .frame(width: 6, height: 6)
                }
            }
        }
    }

    private var cashFlowPage: some View {
        chartPanel(
            title: expensesEnabled ? L10n.text("Day by day") : L10n.text("Daily income"),
            subtitle: expensesEnabled ? L10n.text("Money coming in and going out") : L10n.text("How much you earned each day")
        ) {
            if dailyPoints.isEmpty {
                emptyChart(emptyOperationsMessage)
            } else {
                Chart(dailyPoints) { point in
                    BarMark(
                        x: .value(L10n.text("Day"), point.date, unit: .day),
                        y: .value(L10n.text("Income"), point.income),
                        width: .fixed(14)
                    )
                        .foregroundStyle(AppPalette.moneyGradient)
                        .cornerRadius(3)

                    if expensesEnabled {
                        BarMark(
                            x: .value(L10n.text("Day"), point.date, unit: .day),
                            y: .value(L10n.text("Expense"), -point.expense),
                            width: .fixed(14)
                        )
                            .foregroundStyle(AppPalette.moneySecondary.gradient)
                            .cornerRadius(3)
                        RuleMark(y: .value(L10n.text("Zero"), 0))
                            .foregroundStyle(.secondary.opacity(0.35))
                    }

                    if let selection = cashFlowSelection, selection.date == point.date {
                        RuleMark(x: .value(L10n.text("Selected day"), selection.date))
                            .foregroundStyle(.secondary.opacity(0.28))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    }
                }
                .chartXAxis {
                    AxisMarks(values: chartAxisDates) {
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    }
                }
                .chartYAxis { AxisMarks(position: .leading) }
                .chartOverlay { proxy in
                    GeometryReader { geometry in
                        Rectangle()
                            .fill(.clear)
                            .contentShape(Rectangle())
                            .onContinuousHover { phase in
                                switch phase {
                                case .active(let location):
                                    updateCashFlowSelection(at: location, proxy: proxy, geometry: geometry)
                                case .ended:
                                    cashFlowSelection = nil
                                }
                            }
                    }
                }
                .frame(height: 255)
                .overlay(alignment: .topTrailing) {
                    if let selection = cashFlowSelection {
                        chartTooltip(date: selection.date, value: selection.amount, title: selection.kind.title)
                    }
                }
            }
        }
    }

    private var pulsePage: some View {
        chartPanel(
            title: L10n.text("Monthly pulse"),
            subtitle: expensesEnabled ? L10n.text("How your daily result changed") : L10n.text("How your daily income changed")
        ) {
            if hustlePoints.isEmpty {
                emptyChart(emptyOperationsMessage)
            } else {
                Chart(hustlePoints) { point in
                    AreaMark(x: .value(L10n.text("Day"), point.date, unit: .day), y: .value(L10n.text("Result"), point.value))
                        .foregroundStyle(.blue.opacity(0.13).gradient)
                        .interpolationMethod(.catmullRom)
                    LineMark(x: .value(L10n.text("Day"), point.date, unit: .day), y: .value(L10n.text("Result"), point.value))
                        .foregroundStyle(.blue.gradient)
                        .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                        .interpolationMethod(.catmullRom)
                    if expensesEnabled {
                        RuleMark(y: .value(L10n.text("Zero"), 0)).foregroundStyle(.secondary.opacity(0.3))
                    }
                }
                .chartXAxis {
                    AxisMarks(values: chartAxisDates) {
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    }
                }
                .chartYAxis { AxisMarks(position: .leading) }
                .chartOverlay { proxy in
                    GeometryReader { geometry in
                        Rectangle()
                            .fill(.clear)
                            .contentShape(Rectangle())
                            .onContinuousHover { phase in
                                switch phase {
                                case .active(let location):
                                    updatePulseSelection(at: location, proxy: proxy, geometry: geometry)
                                case .ended:
                                    pulseSelection = nil
                                }
                            }
                    }
                }
                .frame(height: 255)
                .overlay(alignment: .topTrailing) {
                    if let selection = pulseSelection { chartTooltip(date: selection.date, value: selection.value, title: L10n.text("Result")) }
                }
            }
        }
    }

    private func chartTooltip(date: Date, value: Double, title: String) -> some View {
        VStack(alignment: .trailing, spacing: 3) {
            Text(date.formatted(.dateTime.locale(L10n.locale).day().month(.abbreviated))).foregroundStyle(.secondary)
            Text(title + ": " + MoneyText.amount(value)).fontWeight(.semibold)
        }.font(.caption).padding(10).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10)).padding(8).allowsHitTesting(false)
    }

    private func chartPanel<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        StatisticsPanel(title: title, subtitle: subtitle) {
            content()
        }
    }

    private func emptyChart(_ text: String) -> some View {
        ContentUnavailableView(text, systemImage: "chart.xyaxis.line")
            .frame(maxWidth: .infinity, minHeight: 255)
    }

    private func carouselButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .frame(width: 34, height: 34)
                .background(.regularMaterial, in: Circle())
        }
        .buttonStyle(.plain)
    }

    private var isCurrentMonth: Bool {
        calendar.isDate(selectedMonth, equalTo: .now, toGranularity: .month)
    }

    private var emptyOperationsMessage: String {
        isCurrentMonth ? L10n.text("No entries this month yet") : L10n.text("No entries in this month")
    }

    private func moveMonth(by offset: Int) {
        guard let date = calendar.date(byAdding: .month, value: offset, to: selectedMonth) else { return }
        withAnimation(.easeInOut(duration: 0.2)) { selectedMonth = date.startOfMonth }
    }

    private func changePage(by offset: Int) {
        resetSelections()
        withAnimation(.easeInOut(duration: 0.2)) { page = (page + offset + pageCount) % pageCount }
    }

    private func resetSelections() {
        page = min(page, pageCount - 1)
        cashFlowSelection = nil
        pulseSelection = nil
    }

    private func updateCashFlowSelection(at location: CGPoint, proxy: ChartProxy, geometry: GeometryProxy) {
        guard let anchor = proxy.plotFrame else { cashFlowSelection = nil; return }
        let frame = geometry[anchor]
        guard frame.contains(location), let date: Date = proxy.value(atX: location.x - frame.minX),
              let point = dailyPoints.min(by: { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }) else {
            cashFlowSelection = nil
            return
        }
        let zeroY = frame.minY + (proxy.position(forY: 0.0) ?? frame.height)
        let kind: EntryKind = expensesEnabled && location.y > zeroY ? .expense : .income
        let amount = kind == .income ? point.income : point.expense
        cashFlowSelection = amount > 0 ? CashFlowSelection(date: point.date, kind: kind, amount: amount) : nil
    }

    private func updatePulseSelection(at location: CGPoint, proxy: ChartProxy, geometry: GeometryProxy) {
        guard let anchor = proxy.plotFrame else { pulseSelection = nil; return }
        let frame = geometry[anchor]
        guard frame.contains(location), let date: Date = proxy.value(atX: location.x - frame.minX),
              let point = hustlePoints.min(by: { abs($0.date.timeIntervalSince(date)) < abs($1.date.timeIntervalSince(date)) }) else {
            pulseSelection = nil
            return
        }
        pulseSelection = PulseSelection(date: point.date, value: point.value)
    }
}

private struct DailyPoint: Identifiable {
    let date: Date
    let income: Double
    let expense: Double
    var id: Date { date }
}

private struct HustlePoint: Identifiable {
    let date: Date
    let value: Double
    var id: Date { date }
}

private struct CashFlowSelection: Equatable {
    let date: Date
    let kind: EntryKind
    let amount: Double
}

private struct PulseSelection: Equatable {
    let date: Date
    let value: Double
}
