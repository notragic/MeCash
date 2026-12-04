import SwiftUI

enum AppPalette {
    static let money = Color.green
    static let moneySecondary = Color.red
    static let moneyGradient = LinearGradient(
        colors: [money, Color.mint],
        startPoint: .bottom,
        endPoint: .top
    )


}

struct StatisticsSummaryItem: View {
    @AppStorage("appLanguage") private var language = "system"
    let title: String
    let value: String
    let color: Color

    var body: some View {
        let _ = (language)
        VStack(spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .semibold))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
    }
}

struct StatisticsPanel<Content: View>: View {
    let title: String
    let subtitle: String
    let content: Content

    init(title: String, subtitle: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.title3.weight(.semibold))
                Text(subtitle).font(.callout).foregroundStyle(.secondary)
            }
            content
        }
        .padding(22)
        .background(.quaternary.opacity(0.32), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.separator.opacity(0.25), lineWidth: 0.5)
        }
        .frame(minHeight: 345)
    }
}
