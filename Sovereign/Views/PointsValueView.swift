import SwiftUI

struct PointsValueView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @EnvironmentObject private var wallet: WalletStore

    private var catalog: Catalog { catalogStore.catalog }

    private var rows: [(BankProgram, Int, PointValuation)] {
        catalog.programs.compactMap { program in
            let points = wallet.balance(for: program.id)
            guard points > 0, let valuation = catalogStore.valuation(program.id) else { return nil }
            if program.id == "rove" && !wallet.snapshot.includeRove { return nil }
            return (program, points, valuation)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    BrandHeader()
                    Eyebrow(text: "Points Value")
                    Text("What the balances are worth")
                        .font(SovereignTheme.newsreader(32))
                    Text("Conservative figures use cash or portal floors. Optimistic figures use published transfer valuations. Neither is a promise of what a specific award will return.")
                        .font(SovereignTheme.inter(16))
                        .foregroundStyle(SovereignTheme.secondary)

                    totalsCard

                    if rows.isEmpty {
                        SovereignCard {
                            Text("Add cards and balances in Wallet to see a value range.")
                                .font(SovereignTheme.inter(15))
                                .foregroundStyle(SovereignTheme.secondary)
                        }
                    }

                    ForEach(rows, id: \.0.id) { program, points, valuation in
                        SovereignCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(program.name)
                                        .font(SovereignTheme.inter(16, weight: .semibold))
                                    Spacer()
                                    if valuation.verification != "official" {
                                        EstimateBadge()
                                    }
                                }
                                Text("\(points.formatted()) \(program.unitName)")
                                    .font(SovereignTheme.inter(14))
                                    .foregroundStyle(SovereignTheme.secondary)
                                HStack {
                                    valueColumn(title: "Conservative", cpp: valuation.conservativeCpp, points: points)
                                    Spacer()
                                    valueColumn(title: "Optimistic", cpp: valuation.optimisticCpp, points: points)
                                }
                                Text(valuation.notes)
                                    .font(SovereignTheme.inter(13))
                                    .foregroundStyle(SovereignTheme.muted)
                                Text("Source: \(valuation.source.name) · verified \(valuation.lastVerified)")
                                    .font(SovereignTheme.inter(12))
                                    .foregroundStyle(SovereignTheme.muted)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .sovereignScreen()
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var totalsCard: some View {
        let conservative = rows.reduce(0.0) { $0 + TransferMath.dollars(points: $1.1, cpp: $1.2.conservativeCpp) }
        let optimistic = rows.reduce(0.0) { $0 + TransferMath.dollars(points: $1.1, cpp: $1.2.optimisticCpp) }
        return SovereignCard {
            VStack(alignment: .leading, spacing: 8) {
                Eyebrow(text: "Wallet total")
                Text(conservative.formatted(.currency(code: "USD")) + " – " + optimistic.formatted(.currency(code: "USD")))
                    .font(SovereignTheme.newsreader(28))
                Text("Conservative to optimistic range across every entered balance.")
                    .font(SovereignTheme.inter(14))
                    .foregroundStyle(SovereignTheme.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Wallet total from \(conservative.formatted(.currency(code: "USD"))) to \(optimistic.formatted(.currency(code: "USD")))")
    }

    private func valueColumn(title: String, cpp: Double, points: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(SovereignTheme.inter(11, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(SovereignTheme.muted)
            Text(String(format: "%.2f¢", cpp))
                .font(SovereignTheme.inter(18, weight: .medium))
            Text(TransferMath.dollars(points: points, cpp: cpp).formatted(.currency(code: "USD")))
                .font(SovereignTheme.inter(14))
                .foregroundStyle(SovereignTheme.secondary)
        }
    }
}
