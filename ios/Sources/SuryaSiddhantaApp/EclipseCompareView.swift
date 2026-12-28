import SwiftUI
import SuryaSiddhantaCore

struct EclipseCompareView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        let palette = state.palette
        let comp = state.comparison
        let activeEngine: CalculationEngine = state.selectedEngine == .drgganita ? .drgganita : .suryaSiddhanta
        let eclipses = PanchangaCalculator.findEclipses(
            from: state.selectedDate,
            years: 2.0,
            engine: activeEngine,
            applyBija: state.applyBija
        )

        ScrollView {
            VStack(spacing: 14) {
                // Live Side-by-Side Comparison Summary
                VStack(alignment: .leading, spacing: 10) {
                    Text("Sūrya Siddhānta ⇄ Dṛggaṇita Workbench")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)

                    HStack(spacing: 10) {
                        CompareBadge(title: "SS Ayanāṃśa", value: DMSAngle(decimalDegrees: comp.suryaSiddhanta.ayanamsaDegrees).formattedShort, color: palette.accentSaffron, palette: palette)
                        CompareBadge(title: "Dṛk Ayanāṃśa", value: DMSAngle(decimalDegrees: comp.drgganita.ayanamsaDegrees).formattedShort, color: palette.accentDrk, palette: palette)
                        CompareBadge(title: "Δ Diff", value: String(format: "%+.1f′", comp.ayanamsaDeltaArcMin), color: palette.accentGold, palette: palette)
                    }

                    HStack(spacing: 10) {
                        CompareBadge(title: "Sunrise Δ", value: String(format: "%+.1f m", comp.sunriseDeltaMinutes), color: palette.accentGold, palette: palette)
                        CompareBadge(title: "Tithi End Δ", value: comp.tithiEndDeltaMinutes.map { String(format: "%+.0f m", $0) } ?? "—", color: palette.accentGold, palette: palette)
                        CompareBadge(title: "Bīja Mode", value: state.applyBija ? "ON" : "Pure SS", color: state.applyBija ? palette.accentGood : palette.accentSaffron, palette: palette)
                    }
                }
                .astrolabeCard(palette: palette)

                // Upcoming Solar & Lunar Eclipses (Grahaṇa)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Upcoming Grahaṇa (2-Year Scan)")
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .foregroundStyle(palette.textPrimary)
                        Spacer()
                        Text(activeEngine == .drgganita ? "Dṛk" : "Sūrya Siddhānta")
                            .font(.caption2.bold())
                            .foregroundStyle(palette.engineColor(activeEngine))
                    }

                    if eclipses.isEmpty {
                        Text("No eclipses detected in this window.")
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    } else {
                        ForEach(eclipses) { ev in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: ev.isSolar ? "sun.max.trianglebadge.exclamationmark" : "moon.circle.fill")
                                        .foregroundStyle(ev.isSolar ? palette.accentSaffron : palette.accentAlert)
                                    Text(ev.kind.rawValue)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(palette.textPrimary)
                                    Spacer()
                                    Text(String(format: "Mag %.2f", ev.magnitude))
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(Capsule().fill(palette.surfaceElevated))
                                        .foregroundStyle(palette.accentGold)
                                }
                                Text("\(state.formattedDate(ev.madhya)) • Sparśa \(state.formattedTime(ev.sparsha)) • Madhya \(state.formattedTime(ev.madhya)) • Mokṣa \(state.formattedTime(ev.moksha))")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(palette.textSecondary)
                                Text(ev.summaryNote)
                                    .font(.caption2)
                                    .foregroundStyle(palette.textSecondary)
                            }
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                        }
                    }
                }
                .astrolabeCard(palette: palette)
            }
            .padding(14)
        }
        .background(palette.background)
    }
}

private struct CompareBadge: View {
    let title: String
    let value: String
    let color: Color
    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(palette.textSecondary)
            Text(value).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
    }
}
