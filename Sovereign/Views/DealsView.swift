import SwiftUI

struct DealsView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @State private var feed: DealFeed?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    BrandHeader()
                    Eyebrow(text: "Deals")
                    Text("A feed that can go live")
                        .font(SovereignTheme.newsreader(32))
                    Text("Version 1 ships with sample entries, clearly marked. SOVEREIGN can publish a JSON feed later and the app will load it from a URL.")
                        .font(SovereignTheme.inter(16))
                        .foregroundStyle(SovereignTheme.secondary)

                    SovereignCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Deals feed URL")
                                .font(SovereignTheme.inter(15, weight: .semibold))
                            TextField("Leave blank to use sample deals", text: $catalogStore.dealsFeedURL)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.URL)
                                .padding(10)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
                            Button("Reload feed") {
                                Task { await load() }
                            }
                            .font(SovereignTheme.inter(14, weight: .medium))
                            .foregroundStyle(SovereignTheme.goldText)
                        }
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.negative)
                    }

                    if let feed {
                        if feed.isSample {
                            EstimateBadge(text: "Sample feed")
                        }
                        ForEach(feed.deals) { deal in
                            SovereignCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(deal.kind.uppercased())
                                            .font(SovereignTheme.inter(11, weight: .semibold))
                                            .tracking(1.0)
                                            .foregroundStyle(SovereignTheme.goldText)
                                        Spacer()
                                        if deal.isSample { EstimateBadge(text: "Sample") }
                                    }
                                    Text(deal.title)
                                        .font(SovereignTheme.newsreader(22))
                                    Text(deal.valueLabel)
                                        .font(SovereignTheme.inter(15, weight: .medium))
                                    Text(deal.summary)
                                        .font(SovereignTheme.inter(14))
                                        .foregroundStyle(SovereignTheme.secondary)
                                    Text(deal.expires)
                                        .font(SovereignTheme.inter(12))
                                        .foregroundStyle(SovereignTheme.muted)
                                }
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .padding(20)
            }
            .sovereignScreen()
            .navigationBarTitleDisplayMode(.inline)
            .task { await load() }
        }
    }

    private func load() async {
        errorMessage = nil
        let trimmed = catalogStore.dealsFeedURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = URL(string: trimmed), !trimmed.isEmpty {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                feed = try JSONDecoder().decode(DealFeed.self, from: data)
                return
            } catch {
                errorMessage = "Could not load the remote deals feed. Showing sample entries."
            }
        }
        if let url = Bundle.main.url(forResource: "sample-deals", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(DealFeed.self, from: data) {
            feed = decoded
        } else {
            errorMessage = "Sample deals could not be loaded."
        }
    }
}
