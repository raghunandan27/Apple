import SwiftUI
import SuryaSiddhantaCore

struct TimeConverterView: View {
    @Environment(AppState.self) private var state
    @State private var mode: ConvMode = .ghatiToHMS
    @State private var inputGhati: Double = 2
    @State private var inputVighati: Double = 30
    @State private var inputVipala: Double = 0
    @State private var inputHours: Double = 1
    @State private var inputMinutes: Double = 0
    @State private var inputSeconds: Double = 0
    @State private var useSunriseAnchor: Bool = false

    enum ConvMode: String, CaseIterable, Identifiable {
        case ghatiToHMS = "Ghaṭī → HH:MM"
        case hmsToGhati = "HH:MM → Ghaṭī"
        var id: String { rawValue }
    }

    var body: some View {
        let palette = state.palette
        let snap = state.activeSnapshot

        ScrollView {
            VStack(spacing: 14) {
                // Live Vedic Clock Tile
                VStack(alignment: .leading, spacing: 6) {
                    Text("LIVE VEDIC CLOCK (IṢṬAKĀLA FROM SUNRISE)")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.0)
                        .foregroundStyle(palette.accentGold)
                    Text(snap.currentIstakala.formatted)
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundStyle(palette.textPrimary)
                    Text("Sunrise \(state.formattedTime(snap.solar.sunrise)) • Dinamāna \(snap.solar.dinamanaGhati.compact) • Rātrimāna \(snap.solar.ratrimanaGhati.compact)")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .astrolabeCard(palette: palette)

                // Bidirectional Ghaṭī–Vighaṭī ↔ HH:MM:SS Converter
                VStack(alignment: .leading, spacing: 12) {
                    Picker("Direction", selection: $mode) {
                        ForEach(ConvMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Anchor to local Sunrise (Iṣṭakāla clock time)", isOn: $useSunriseAnchor)
                        .font(.caption)
                        .tint(palette.accentGold)

                    if mode == .ghatiToHMS {
                        let out = VedicTimeConverter.toHMS(ghati: inputGhati, vighati: inputVighati, vipala: inputVipala)
                        let anchored = VedicTimeConverter.dateFromIstakala(
                            GhatiTime(ghati: Int(inputGhati), vighati: Int(inputVighati), vipala: inputVipala),
                            sunrise: snap.solar.sunrise
                        )

                        VStack(spacing: 8) {
                            SliderRow(title: "Ghaṭī (Nāḍī)", value: $inputGhati, range: 0...60, step: 1, palette: palette)
                            SliderRow(title: "Vighaṭī (Pala)", value: $inputVighati, range: 0...59, step: 1, palette: palette)
                            SliderRow(title: "Vipala", value: $inputVipala, range: 0...59, step: 1, palette: palette)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("MODERN EQUIVALENT")
                                .font(.caption2.bold())
                                .foregroundStyle(palette.accentGold)
                            Text(VedicTimeConverter.formatHMS(totalSeconds: out.totalSeconds))
                                .font(.system(size: 26, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.textPrimary)
                            if useSunriseAnchor {
                                Text("Local Clock Time: \(state.formattedTimeWithSec(anchored))")
                                    .font(.caption.monospaced())
                                    .foregroundStyle(palette.accentDrk)
                            }
                            let b = VedicTimeConverter.breakdown(totalSeconds: out.totalSeconds)
                            Text(String(format: "%.1f Prāṇas • %.3f Muhūrtas • %.3f Prahara", b.pranas, b.muhurtas, b.praharas))
                                .font(.caption2)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                    } else {
                        let out = VedicTimeConverter.toGhati(hours: inputHours, minutes: inputMinutes, seconds: inputSeconds)
                        let clockDate: Date = {
                        var localCal = Calendar(identifier: .gregorian)
                        localCal.timeZone = state.selectedLocation.timeZone
                        return localCal.startOfDay(for: state.selectedDate)
                        .addingTimeInterval(inputHours * 3600 + inputMinutes * 60 + inputSeconds)
                        }()
                        let anchoredGhati = VedicTimeConverter.istakala(at: clockDate, since: snap.solar.sunrise)

                        VStack(spacing: 8) {
                            SliderRow(title: "Hours", value: $inputHours, range: 0...24, step: 1, palette: palette)
                            SliderRow(title: "Minutes", value: $inputMinutes, range: 0...59, step: 1, palette: palette)
                            SliderRow(title: "Seconds", value: $inputSeconds, range: 0...59, step: 1, palette: palette)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(useSunriseAnchor ? "IṢṬAKĀLA FROM SUNRISE" : "VEDIC DURATION")
                                .font(.caption2.bold())
                                .foregroundStyle(palette.accentGold)
                            Text((useSunriseAnchor ? anchoredGhati : out).formatted)
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundStyle(palette.textPrimary)
                            Text(String(format: "%.4f Ghaṭīs • %.1f Prāṇas",
                                        (useSunriseAnchor ? anchoredGhati : out).totalGhatis,
                                        (inputHours * 3600 + inputMinutes * 60 + inputSeconds) / 4.0))
                                .font(.caption2)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                    }

                    // Quick Classical Presets
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(VedicTimeConverter.presets) { p in
                                Button {
                                    mode = .ghatiToHMS
                                    inputGhati = p.ghati
                                    inputVighati = p.vighati
                                    inputVipala = 0
                                } label: {
                                    Text(p.title)
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Capsule().fill(palette.surfaceElevated))
                                        .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))
                                        .foregroundStyle(palette.textPrimary)
                                }
                            }
                        }
                    }
                }
                .astrolabeCard(palette: palette)

                // Classical Śloka Reference Library
                VStack(alignment: .leading, spacing: 10) {
                    Text("Classical Sūrya Siddhānta Ślokas")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)
                    ForEach(SuryaSiddhantaConstants.shlokas) { s in
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(s.chapter) • v.\(s.verse) — \(s.topic)")
                                .font(.caption.bold())
                                .foregroundStyle(palette.accentGold)
                            if state.showSanskrit {
                                Text(s.devanagari)
                                    .font(.caption)
                                    .foregroundStyle(palette.textPrimary)
                            }
                            Text(s.meaning)
                                .font(.caption2)
                                .foregroundStyle(palette.textSecondary)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 12).fill(palette.surfaceElevated))
                    }
                }
                .astrolabeCard(palette: palette)
            }
            .padding(14)
        }
        .background(palette.background)
    }
}

private struct SliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let palette: ThemePalette

    var body: some View {
        HStack {
            Text(title).font(.caption.weight(.semibold)).frame(width: 96, alignment: .leading).foregroundStyle(palette.textSecondary)
            Slider(value: $value, in: range, step: step).tint(palette.accentSaffron)
            Text(String(format: "%.0f", value)).font(.system(size: 13, weight: .bold, design: .monospaced)).frame(width: 30, alignment: .trailing).foregroundStyle(palette.textPrimary)
        }
    }
}
