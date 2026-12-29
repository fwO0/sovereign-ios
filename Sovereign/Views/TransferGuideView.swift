import SwiftUI

struct TransferGuideView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @EnvironmentObject private var wallet: WalletStore
    @State private var selectedProgramId: String = "chase-ur"

    private var catalog: Catalog { catalogStore.catalog }

    private var activeBonuses: [TransferBonus] {
        TransferMath.activeBonuses(catalog.bonuses, on: Date())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    BrandHeader()
                    Eyebrow(text: "Transfer guide")
                    Text("Every partner, with the path")
                        .font(SovereignTheme.newsreader(32))
                    Text("Ratios, minima, timing, and the steps for each bank program. Bonuses disappear from this list after their end date.")
                        .font(SovereignTheme.inter(16))
                        .foregroundStyle(SovereignTheme.secondary)

                    bonusSection
                    upcomingSection

                    Picker("Program", selection: $selectedProgramId) {
                        ForEach(catalog.programs) { program in
                            Text(program.shortName).tag(program.id)
                        }
                    }
                    .pickerStyle(.menu)
                    .accessibilityLabel("Bank program")

                    if let program = catalog.programs.first(where: { $0.id == selectedProgramId }) {
                        programHeader(program)
                        let transfers = catalog.transfers.filter { $0.fromProgramId == program.id }
                        ForEach(transfers) { transfer in
                            NavigationLink {
                                TransferDetailView(transfer: transfer)
                            } label: {
                                transferRow(transfer)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    settingsCard
                }
                .padding(20)
            }
            .sovereignScreen()
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var bonusSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current transfer bonuses")
                .font(SovereignTheme.newsreader(24))
            if activeBonuses.isEmpty {
                SovereignCard {
                    Text("No active transfer bonuses in the current dataset.")
                        .font(SovereignTheme.inter(15))
                        .foregroundStyle(SovereignTheme.secondary)
                }
            }
            ForEach(activeBonuses) { bonus in
                SovereignCard {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("\(name(bonus.fromProgramId)) → \(loyaltyName(bonus.toProgramId))")
                                .font(SovereignTheme.inter(16, weight: .semibold))
                            Spacer()
                            Text(bonusLabel(bonus))
                                .font(SovereignTheme.inter(14, weight: .medium))
                                .foregroundStyle(SovereignTheme.goldText)
                        }
                        Text("\(bonus.startDate) to \(bonus.endDate)")
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.secondary)
                        Text(bonus.notes)
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.muted)
                        Text("Source: \(bonus.source.name)")
                            .font(SovereignTheme.inter(12))
                            .foregroundStyle(SovereignTheme.muted)
                        if bonus.targeted {
                            Text("May be targeted or card-specific. Confirm in your account.")
                                .font(SovereignTheme.inter(12))
                                .foregroundStyle(SovereignTheme.goldText)
                        }
                    }
                }
            }
        }
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Announced changes")
                .font(SovereignTheme.newsreader(24))
            ForEach(catalog.upcomingChanges) { change in
                SovereignCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(change.title)
                            .font(SovereignTheme.inter(16, weight: .semibold))
                        Text(change.detail)
                            .font(SovereignTheme.inter(14))
                            .foregroundStyle(SovereignTheme.secondary)
                        Text("Effective \(change.effectiveDate)")
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.goldText)
                    }
                }
            }
        }
    }

    private func programHeader(_ program: BankProgram) -> some View {
        SovereignCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(program.name)
                    .font(SovereignTheme.newsreader(22))
                Text(program.poolingNote)
                    .font(SovereignTheme.inter(14))
                    .foregroundStyle(SovereignTheme.secondary)
                Text("Minimum \(program.transferMinimum.formatted()) · increment \(program.transferIncrement.formatted())")
                    .font(SovereignTheme.inter(13))
                    .foregroundStyle(SovereignTheme.muted)
            }
        }
    }

    private func transferRow(_ transfer: TransferPartner) -> some View {
        let ratio = TransferMath.ratio(for: transfer, cards: wallet.heldCards(in: catalog), on: Date())
        let minimum = transfer.minimum ?? 0
        let increment = transfer.increment ?? minimum
        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(loyaltyName(transfer.toProgramId))
                    .font(SovereignTheme.inter(16, weight: .medium))
                    .foregroundStyle(SovereignTheme.ink)
                Text("\(ratio.from):\(ratio.to) · min \(minimum.formatted()) · step \(increment.formatted())")
                    .font(SovereignTheme.inter(13))
                    .foregroundStyle(SovereignTheme.secondary)
                Text(transfer.typicalTime)
                    .font(SovereignTheme.inter(12))
                    .foregroundStyle(SovereignTheme.muted)
                    .lineLimit(2)
            }
            Spacer()
            if transfer.verification != "official" {
                EstimateBadge(text: transfer.verification == "partner-official" ? "Partner" : "Check")
            }
            Image(systemName: "chevron.right")
                .foregroundStyle(SovereignTheme.muted)
        }
        .padding(14)
        .background(SovereignTheme.surface)
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
        .accessibilityElement(children: .combine)
    }

    private var settingsCard: some View {
        SovereignCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Refresh data later")
                    .font(SovereignTheme.inter(16, weight: .semibold))
                Text("Paste a remote catalog URL to replace the bundled JSON without an app update. Leave blank to keep the bundled dataset.")
                    .font(SovereignTheme.inter(13))
                    .foregroundStyle(SovereignTheme.secondary)
                TextField("https://…/sovereign-catalog.json", text: $catalogStore.remoteCatalogURL)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .padding(10)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
                Button("Refresh catalog") {
                    Task { await catalogStore.refreshFromRemoteIfConfigured() }
                }
                .font(SovereignTheme.inter(14, weight: .medium))
                .foregroundStyle(SovereignTheme.goldText)
                if let loadError = catalogStore.loadError {
                    Text(loadError)
                        .font(SovereignTheme.inter(12))
                        .foregroundStyle(SovereignTheme.negative)
                }
                Text("Dataset \(catalog.datasetVersion) · last verified \(catalog.lastVerified)")
                    .font(SovereignTheme.inter(12))
                    .foregroundStyle(SovereignTheme.muted)
            }
        }
    }

    private func name(_ id: String) -> String {
        catalog.programs.first { $0.id == id }?.shortName ?? id
    }

    private func loyaltyName(_ id: String) -> String {
        catalog.loyaltyPrograms.first { $0.id == id }?.name ?? id
    }

    private func bonusLabel(_ bonus: TransferBonus) -> String {
        if bonus.bonusPercent == bonus.bonusPercentMax {
            return "+\(Int(bonus.bonusPercent))%"
        }
        return "+\(Int(bonus.bonusPercent))–\(Int(bonus.bonusPercentMax))%"
    }
}

struct TransferDetailView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @EnvironmentObject private var wallet: WalletStore
    let transfer: TransferPartner

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                let partner = catalogStore.loyalty(transfer.toProgramId)
                let program = catalogStore.program(transfer.fromProgramId)
                Eyebrow(text: program?.shortName ?? "Transfer")
                Text(partner?.name ?? transfer.toProgramId)
                    .font(SovereignTheme.newsreader(30))
                let ratio = TransferMath.ratio(for: transfer, cards: wallet.heldCards(in: catalogStore.catalog), on: Date())
                Text("Published ratio: \(ratio.from):\(ratio.to)")
                    .font(SovereignTheme.inter(16, weight: .medium))
                if let minimum = transfer.minimum {
                    Text("Minimum \(minimum.formatted()) · increment \((transfer.increment ?? minimum).formatted())")
                        .font(SovereignTheme.inter(14))
                        .foregroundStyle(SovereignTheme.secondary)
                }
                Text(transfer.typicalTime)
                    .font(SovereignTheme.inter(14))
                    .foregroundStyle(SovereignTheme.secondary)

                if let bonus = TransferMath.matchingBonus(
                    from: transfer.fromProgramId,
                    to: transfer.toProgramId,
                    bonuses: catalogStore.catalog.bonuses,
                    on: Date()
                ) {
                    SovereignCard {
                        Text("Active bonus: +\(Int(bonus.bonusPercent))% through \(bonus.endDate)")
                            .font(SovereignTheme.inter(15, weight: .medium))
                        Text(bonus.notes)
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.secondary)
                    }
                }

                Text("How to transfer")
                    .font(SovereignTheme.newsreader(22))
                ForEach(Array(transfer.howTo.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(SovereignTheme.inter(13, weight: .semibold))
                            .foregroundStyle(SovereignTheme.goldText)
                            .frame(width: 18)
                        Text(step)
                            .font(SovereignTheme.inter(15))
                    }
                }

                if !transfer.quirks.isEmpty {
                    Text("Partner notes")
                        .font(SovereignTheme.newsreader(22))
                    ForEach(transfer.quirks, id: \.self) { quirk in
                        Text("· \(quirk)")
                            .font(SovereignTheme.inter(14))
                            .foregroundStyle(SovereignTheme.secondary)
                    }
                }

                Text("Source: \(transfer.source.name)")
                    .font(SovereignTheme.inter(12))
                    .foregroundStyle(SovereignTheme.muted)
                Text("Last verified \(transfer.lastVerified)")
                    .font(SovereignTheme.inter(12))
                    .foregroundStyle(SovereignTheme.muted)
                if transfer.verification != "official" {
                    EstimateBadge(text: "Confirm before transfer")
                }
            }
            .padding(20)
        }
        .sovereignScreen()
        .navigationBarTitleDisplayMode(.inline)
    }
}
