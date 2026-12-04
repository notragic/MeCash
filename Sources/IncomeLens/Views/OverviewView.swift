import SwiftUI

struct OverviewView: View {
    @AppStorage("appLanguage") private var language = "system"
    var body: some View {
        let _ = (language)
        GeometryReader { geometry in
            ScrollView {
                VStack {
                    QuickEntryView()
                }
                .frame(maxWidth: 680)
                .padding(.horizontal, 36)
                .padding(.vertical, 30)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .center)
            }
        }
        .navigationTitle("MeCash")
    }
}
