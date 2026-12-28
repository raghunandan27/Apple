import SwiftUI
import SuryaSiddhantaCore

struct PanchangaView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        let palette = state.palette
        let comp = state.comparison
        let snap = state.activeSnapshot
        let isCompare = state.selectedEngine == .compare
        let isKn = state.language == .kannada
        let effEngine: CalculationEngine = state.selectedEngine == .drgganita ? .drgganita : .suryaSiddhanta
        let arunodaya = MadhvaPanchanga.arunodayaStart(sunrise: snap.solar.sunrise)
        let todayEk = state.madhvaMode ? MadhvaPanchanga.evaluateDay(date: state.selectedDate, location: state.selectedLocation, engine: effEngine, applyBija: state.applyBija) : nil
        let upcomingFest = state.madhvaMode ? MadhvaFestivals.upcoming(from: state.selectedDate, days: 365, location: state.selectedLocation, engine: effEngine, applyBija: state.applyBija) : []

        ScrollView {
            @Bindable var bindable = state
            VStack(spacing: 14) {
                // Inline Quick Date Selector (Prev / DatePicker / Next / Today)
                HStack(spacing: 8) {
                    Button {
                        state.selectedDate = state.selectedDate.addingTimeInterval(-86_400)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.caption.bold())
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(palette.surfaceElevated))
                            .foregroundStyle(palette.textPrimary)
                    }
                    DatePicker("", selection: $bindable.selectedDate, displayedComponents: .date)
                        .labelsHidden()
                        .tint(palette.accentGold)
                    Button {
                        state.selectedDate = state.selectedDate.addingTimeInterval(86_400)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(palette.surfaceElevated))
                            .foregroundStyle(palette.textPrimary)
                    }
                    Spacer()
                    Button(isKn ? "ಇಂದು" : "Today") {
                        state.selectedDate = Date()
                    }
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(palette.surfaceElevated))
                    .foregroundStyle(palette.accentGold)
                }
                .astrolabeCard(palette: palette, cornerRadius: 14)

                // Hero: Live Vedic Iṣṭakāla & Sunrise Card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isCompare ? "DUAL ENGINE COMPARISON" : snap.engine.shortTitle.uppercased())
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(1.1)
                                .foregroundStyle(palette.engineColor(state.selectedEngine))
                            Text(snap.currentIstakala.formatted)
                                .font(.system(size: 26, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.textPrimary)
                            Text("Iṣṭakāla since local Sunrise • \(state.formattedTimeWithSec(state.selectedDate))")
                                .font(.caption)
                                .foregroundStyle(palette.textSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(snap.varaName)
                                .font(.system(size: 13, weight: .semibold, design: .serif))
                                .foregroundStyle(palette.accentGold)
                            if state.showSanskrit {
                                Text(snap.varaSanskrit)
                                    .font(.caption)
                                    .foregroundStyle(palette.textSecondary)
                            }
                            Text(String(format: "Ahargaṇa: %.2f", snap.samkalpa.ahargana))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(palette.textSecondary)
                        }
                    }

                    Divider().overlay(palette.border)

                    HStack(spacing: 12) {
                        SolarMetricPill(
                            title: "Sunrise",
                            value: state.formattedTime(snap.solar.sunrise),
                            sub: isCompare ? String(format: "Δ %.1f min", comp.sunriseDeltaMinutes) : "Sūryodaya",
                            palette: palette
                        )
                        SolarMetricPill(
                            title: "Sunset",
                            value: state.formattedTime(snap.solar.sunset),
                            sub: "Sūryāsta",
                            palette: palette
                        )
                        SolarMetricPill(
                            title: "Dinamāna",
                            value: snap.solar.dinamanaGhati.compact,
                            sub: String(format: "%.2f hrs", snap.solar.dinamanaHours),
                            palette: palette
                        )
                    }
                }
                .astrolabeCard(palette: palette)

                // Saṃkalpa Banner
                VStack(alignment: .leading, spacing: 6) {
                    Text("SAṀKALPA • \(snap.samkalpa.samvatsaraName.uppercased())")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.0)
                        .foregroundStyle(palette.accentGold)
                    Text("Kali \(snap.samkalpa.kaliElapsedYears) • Śaka \(snap.samkalpa.shakaYear) • Vikrama \(snap.samkalpa.vikramaYear)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(palette.textPrimary)
                    Text("\(snap.samkalpa.ayana) • \(snap.samkalpa.rtu) • \(snap.samkalpa.masa) • \(snap.samkalpa.paksha)")
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .astrolabeCard(palette: palette)

                // Vyatīpāta / Vaidhṛti alert if active
                if let warn = snap.vyatipataWarning {
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(palette.accentAlert)
                        Text(warn)
                            .font(.caption)
                            .foregroundStyle(palette.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .astrolabeCard(palette: palette)
                }

                // Mādhva Aruṇodaya & Ekādaśī Nirṇaya Card
                if state.madhvaMode {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(isKn ? "ಮಾಧ್ವ ಏಕಾದಶೀ ಮತ್ತು ಅರುಣೋದಯ" : "MĀDHVA NIRṆAYA • ARUṆODAYA")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.9)
                                .foregroundStyle(palette.accentGold)
                            Spacer()
                            Text("\(isKn ? "ಅರುಣೋದಯ" : "Aruṇodaya") \(state.formattedTime(arunodaya))")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(palette.textSecondary)
                        }
                        if let ek = todayEk {
                            Text(isKn ? ek.status.kannadaLabel : ek.status.rawValue)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(ek.status == .dashamiViddha ? palette.accentAlert : palette.accentGood)
                            Text(isKn ? ek.noteKn : ek.noteEn)
                                .font(.caption2)
                                .foregroundStyle(palette.textSecondary)
                            if let ps = ek.paranaStart, let pe = ek.paranaEnd {
                                Text("\(isKn ? "ಪಾರಣಾ ಕಾಲ" : "Pāraṇa"): \(state.formattedTime(ps)) – \(state.formattedTime(pe))")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(palette.accentGold)
                            }
                        } else {
                            let amantaIdx = MadhvaPanchanga.amantaMasaIndex(at: state.selectedDate, engine: effEngine, applyBija: state.applyBija)
                            Text("\(isKn ? "ಅಮಾಂತ ಮಾಸ" : "Amānta Māsa"): \(isKn ? KannadaNames.masas[amantaIdx] : SuryaSiddhantaConstants.masas[amantaIdx])")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(palette.textPrimary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .astrolabeCard(palette: palette)
                }

                // Five Limbs (Pañca-Aṅga)
                VStack(spacing: 10) {
                    PanchangaLimbCard(
                        label: "Tithi",
                        limb: snap.tithi,
                        otherLimb: isCompare ? comp.drgganita.tithi : nil,
                        deltaText: isCompare ? comp.tithiEndDeltaMinutes.map { String(format: "Δ %+.0f min", $0) } : nil,
                        palette: palette,
                        state: state
                    )
                    PanchangaLimbCard(
                        label: "Nakṣatra",
                        limb: snap.nakshatra,
                        otherLimb: isCompare ? comp.drgganita.nakshatra : nil,
                        deltaText: nil,
                        palette: palette,
                        state: state
                    )
                    PanchangaLimbCard(
                        label: "Yoga",
                        limb: snap.yoga,
                        otherLimb: isCompare ? comp.drgganita.yoga : nil,
                        deltaText: nil,
                        palette: palette,
                        state: state
                    )
                    PanchangaLimbCard(
                        label: "Karaṇa",
                        limb: snap.karana,
                        otherLimb: isCompare ? comp.drgganita.karana : nil,
                        deltaText: nil,
                        palette: palette,
                        state: state
                    )
                }

                // Ayanāṃśa Summary Card
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Ayanāṃśa • \(snap.ayanamsaMode.displayName)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(palette.textPrimary)
                        Text(DMSAngle(decimalDegrees: snap.ayanamsaDegrees).formatted)
                            .font(.system(size: 16, weight: .bold, design: .monospaced))
                            .foregroundStyle(palette.accentGold)
                    }
                    Spacer()
                    if isCompare {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("Dṛk (Lahiri)")
                                .font(.caption2)
                                .foregroundStyle(palette.accentDrk)
                            Text(DMSAngle(decimalDegrees: comp.drgganita.ayanamsaDegrees).formattedShort)
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundStyle(palette.accentDrk)
                            Text(String(format: "Δ %+.1f′", comp.ayanamsaDeltaArcMin))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(palette.textSecondary)
                        }
                    }
                }
                .astrolabeCard(palette: palette)

                // Auspicious & Inauspicious Windows (Rāhu Kāla, Abhijit, etc.)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Muhūrta & Kāla Windows")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)
                    ForEach(snap.specialWindows) { win in
                        HStack {
                            Circle()
                                .fill(win.isAuspicious ? palette.accentGood : palette.accentAlert)
                                .frame(width: 8, height: 8)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(win.name)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(palette.textPrimary)
                                if state.showSanskrit {
                                    Text(win.sanskrit)
                                        .font(.caption2)
                                        .foregroundStyle(palette.textSecondary)
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 1) {
                                Text("\(state.formattedTime(win.start)) – \(state.formattedTime(win.end))")
                                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                                    .foregroundStyle(palette.textPrimary)
                                Text("\(win.startGhati.compact) – \(win.endGhati.compact)")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(palette.textSecondary)
                            }
                        }
                    }
                }
                .astrolabeCard(palette: palette)

                // Annual Mādhva Festivals & Ārādhanā Card
                if state.madhvaMode && !upcomingFest.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(isKn ? "ಮಾಧ್ವ ಹಬ್ಬಗಳು ಮತ್ತು ಆರಾಧನೆ" : "Mādhva Festivals & Ārādhanā")
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .foregroundStyle(palette.textPrimary)
                        ForEach(upcomingFest.prefix(10)) { ev in
                            HStack {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(isKn ? ev.nameKn : ev.nameEn)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(palette.textPrimary)
                                    Text(ev.category)
                                        .font(.caption2)
                                        .foregroundStyle(palette.textSecondary)
                                }
                                Spacer()
                                Text(state.formattedDate(ev.date))
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(palette.accentGold)
                            }
                        }
                    }
                    .astrolabeCard(palette: palette)
                }
            }
            .padding(14)
        }
        .background(palette.background)
    }
}

private struct SolarMetricPill: View {
    let title: String
    let value: String
    let sub: String
    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(palette.textSecondary)
            Text(value).font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(palette.textPrimary)
            Text(sub).font(.system(size: 9)).foregroundStyle(palette.accentGold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
    }
}

private struct PanchangaLimbCard: View {
    let label: String
    let limb: PanchangaLimb
    let otherLimb: PanchangaLimb?
    let deltaText: String?
    let palette: ThemePalette
    let state: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.9)
                    .foregroundStyle(palette.accentGold)
                Spacer()
                if let end = limb.endDate {
                    Text("Ends \(state.formattedTime(end)) (\(limb.endGhati?.compact ?? ""))")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(palette.textSecondary)
                }
            }
            HStack(alignment: .firstTextBaseline) {
                Text(limb.name)
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundStyle(palette.textPrimary)
                Spacer()
                if state.showSanskrit {
                    Text(limb.sanskrit)
                        .font(.caption)
                        .foregroundStyle(palette.textSecondary)
                }
            }
            ProgressView(value: limb.progress)
                .tint(palette.engineColor(state.selectedEngine))
            HStack {
                Text(limb.secondaryLabel).font(.caption2).foregroundStyle(palette.textSecondary)
                Spacer()
                Text(String(format: "%.1f%%", limb.progress * 100.0))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(palette.textSecondary)
            }
            if let other = otherLimb {
                Divider().overlay(palette.border)
                HStack {
                    Text("Dṛggaṇita: \(other.name)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(palette.accentDrk)
                    Spacer()
                    if let d = deltaText {
                        Text(d)
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(palette.accentGold)
                    }
                }
            }
        }
        .astrolabeCard(palette: palette)
    }
}
