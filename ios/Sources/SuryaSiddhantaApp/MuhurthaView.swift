import SwiftUI
import SuryaSiddhantaCore

struct MuhurthaView: View {
    @Environment(AppState.self) private var state
    @State private var selectedScenarioId: String = MuhurthaEngine.scenarios[0].id

    var body: some View {
        @Bindable var bindable = state
        let palette = state.palette
        let snap = state.activeSnapshot
        let isKn = state.language == .kannada
        let scenario = MuhurthaEngine.scenarios.first(where: { $0.id == selectedScenarioId }) ?? MuhurthaEngine.scenarios[0]
        let moonPos = snap.grahas.first(where: { $0.graha == .moon })!
        let tara = MuhurthaEngine.taraBala(janmaNakIndex: state.janmaNakIndex, dayNakIndex: moonPos.nakshatraIndex)
        let candra = MuhurthaEngine.candraBala(janmaRashiIndex: state.janmaRashiIndex, moonRashiIndex: moonPos.rashi.rawValue)
        let evalToday = MuhurthaEngine.evaluate(scenario: scenario, snapshot: snap, janmaNakIndex: state.janmaNakIndex)
        let bestDates = MuhurthaEngine.findBestDates(
            scenario: scenario,
            from: state.selectedDate,
            days: 60,
            location: state.selectedLocation,
            engine: state.selectedEngine == .drgganita ? .drgganita : .suryaSiddhanta,
            janmaNakIndex: state.janmaNakIndex,
            applyBija: state.applyBija
        )

        ScrollView {
            VStack(spacing: 14) {
                // Personal Tārā Bala & Candra Bala Card
                VStack(alignment: .leading, spacing: 10) {
                    Text(isKn ? "ತಾರಾ ಬಲ ಮತ್ತು ಚಂದ್ರ ಬಲ" : "TĀRĀ BALA & CANDRA BALA")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.0)
                        .foregroundStyle(palette.accentGold)

                    HStack {
                        Picker(isKn ? "ಜನ್ಮ ನಕ್ಷತ್ರ" : "Janma Nakṣatra", selection: $bindable.janmaNakIndex) {
                            ForEach(0..<27, id: \.self) { i in
                                Text(isKn ? KannadaNames.nakshatras[i] : SuryaSiddhantaConstants.nakshatras[i].name).tag(i)
                            }
                        }
                        Picker(isKn ? "ಜನ್ಮ ರಾಶಿ" : "Janma Rāśi", selection: $bindable.janmaRashiIndex) {
                            ForEach(0..<12, id: \.self) { i in
                                Text(isKn ? KannadaNames.rashis[i] : Rashi(rawValue: i)!.sanskritName).tag(i)
                            }
                        }
                    }

                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isKn ? "ಇಂದಿನ ತಾರಾ" : "Today's Tārā").font(.caption2).foregroundStyle(palette.textSecondary)
                            Text("\(tara.taraNumber). \(isKn ? tara.nameKn : tara.nameEn)")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(tara.isFavorable ? palette.accentGood : palette.accentAlert)
                            Text(isKn ? tara.meaningKn : tara.meaningEn).font(.caption2).foregroundStyle(palette.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(isKn ? "ಚಂದ್ರ ಬಲ" : "Candra Bala").font(.caption2).foregroundStyle(palette.textSecondary)
                            Text(isKn ? candra.labelKn : candra.labelEn)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(candra.isFavorable ? palette.accentGood : palette.accentAlert)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
                    }
                }
                .astrolabeCard(palette: palette)

                // Scenario Selector (Garbhādhāna, Puṃsavana, Sīmantonnayana, Vivāha, etc.)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(MuhurthaEngine.scenarios) { sc in
                            let active = sc.id == scenario.id
                            Button {
                                selectedScenarioId = sc.id
                            } label: {
                                Text(isKn ? sc.nameKn : sc.nameEn)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(active ? palette.accentSaffron : palette.surfaceElevated))
                                    .foregroundStyle(active ? .black : palette.textPrimary)
                            }
                        }
                    }
                }

                // Today's Suitability Card
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isKn ? scenario.nameKn : scenario.nameEn)
                                .font(.system(size: 16, weight: .bold, design: .serif))
                                .foregroundStyle(palette.textPrimary)
                            Text(scenario.devanagari).font(.caption).foregroundStyle(palette.textSecondary)
                        }
                        Spacer()
                        Text("\(evalToday.score)%")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundStyle(evalToday.score >= 70 ? palette.accentGood : palette.accentGold)
                    }
                    Text(isKn ? scenario.summaryKn : scenario.summaryEn)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                    HStack(spacing: 8) {
                        RuleChip(label: isKn ? "ತಿಥಿ" : "Tithi", ok: evalToday.tithiOK, palette: palette)
                        RuleChip(label: isKn ? "ವಾರ" : "Vāra", ok: evalToday.varaOK, palette: palette)
                        RuleChip(label: isKn ? "ನಕ್ಷತ್ರ" : "Nakṣatra", ok: evalToday.nakshatraOK, palette: palette)
                        RuleChip(label: isKn ? "ತಾರಾ" : "Tārā", ok: evalToday.taraOK, palette: palette)
                    }
                }
                .astrolabeCard(palette: palette)

                // Best Upcoming Dates (60-Day Scan)
                VStack(alignment: .leading, spacing: 8) {
                    Text(isKn ? "ಮುಂದಿನ 60 ದಿನಗಳ ಶ್ರೇಷ್ಠ ದಿನಗಳು" : "Best Upcoming Dates (60-Day Scan)")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)
                    ForEach(bestDates.prefix(12)) { d in
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(state.formattedDate(d.date))
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(palette.textPrimary)
                                Text("\(d.tithiName) • \(d.nakshatraName) • \(isKn ? d.tara.nameKn : d.tara.nameEn)")
                                    .font(.caption2)
                                    .foregroundStyle(palette.textSecondary)
                            }
                            Spacer()
                            Text("\(d.score)%")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.accentGood)
                        }
                        Divider().overlay(palette.border)
                    }
                }
                .astrolabeCard(palette: palette)
            }
            .padding(14)
        }
        .background(palette.background)
    }
}

private struct RuleChip: View {
    let label: String
    let ok: Bool
    let palette: ThemePalette

    var body: some View {
        Text("\(ok ? "✓" : "✕") \(label)")
            .font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill((ok ? palette.accentGood : palette.accentAlert).opacity(0.18)))
            .foregroundStyle(ok ? palette.accentGood : palette.accentAlert)
    }
}
