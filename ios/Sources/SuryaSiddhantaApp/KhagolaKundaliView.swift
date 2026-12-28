import SwiftUI
import SuryaSiddhantaCore

struct KhagolaKundaliView: View {
    @Environment(AppState.self) private var state
    @State private var divisional: Divisional = .d1

    enum Divisional: String, CaseIterable, Identifiable {
        case d1 = "Rāśi (D1)"
        case d9 = "Navāṃśa (D9)"
        var id: String { rawValue }
    }

    var body: some View {
        @Bindable var bindable = state
        let palette = state.palette
        let snap = state.activeSnapshot

        ScrollView {
            VStack(spacing: 14) {
                // Khagola Celestial Wheel
                VStack(alignment: .leading, spacing: 8) {
                    Text("Khagola • Nirayana & Sāyana Ecliptic Wheel")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)
                    KhagolaWheelCanvas(snap: snap, palette: palette)
                        .frame(height: 260)
                    Text("Shows the 12 sidereal Rāśis, 9 Grahas, Lagna ascendant, and the active Ayanāṃśa gap (\(DMSAngle(decimalDegrees: snap.ayanamsaDegrees).formattedShort)).")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
                .astrolabeCard(palette: palette)

                // Kuṇḍalī Style Controls
                VStack(spacing: 10) {
                    HStack {
                        Picker("Chart", selection: $divisional) {
                            ForEach(Divisional.allCases) { d in
                                Text(d.rawValue).tag(d)
                            }
                        }
                        .pickerStyle(.segmented)

                        Picker("Style", selection: $bindable.chartStyle) {
                            ForEach(AppState.KundaliStyle.allCases) { s in
                                Text(s.rawValue).tag(s)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    KundaliGridView(
                        grahas: snap.grahas,
                        lagnaLon: snap.lagnaLongitude,
                        isNavamsha: divisional == .d9,
                        style: state.chartStyle,
                        palette: palette
                    )
                    .frame(height: 280)
                }
                .astrolabeCard(palette: palette)

                // Samrāṭ Yantra / Śaṅku (Gnomon) Shadow Card
                VStack(alignment: .leading, spacing: 6) {
                    Text("Śaṅku (Gnomon) & Solar Projection")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)
                    HStack {
                        MetricTile(title: "Altitude", value: String(format: "%.1f°", snap.solar.solarAltitudeNowDeg), palette: palette)
                        MetricTile(title: "Azimuth", value: String(format: "%.1f°", snap.solar.solarAzimuthNowDeg), palette: palette)
                        MetricTile(
                            title: "Shadow (12a)",
                            value: snap.solar.gnomonShadowRatio.map { String(format: "%.2f aṅg", $0 * 12.0) } ?? "Night",
                            palette: palette
                        )
                    }
                }
                .astrolabeCard(palette: palette)
            }
            .padding(14)
        }
        .background(palette.background)
    }
}

private struct MetricTile: View {
    let title: String
    let value: String
    let palette: ThemePalette

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(palette.textSecondary)
            Text(value).font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(palette.accentGold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 10).fill(palette.surfaceElevated))
    }
}

private struct KhagolaWheelCanvas: View {
    let snap: PanchangaSnapshot
    let palette: ThemePalette

    var body: some View {
        Canvas { ctx, size in
            let cx: CGFloat = size.width / 2
            let cy: CGFloat = size.height / 2
            let outerR: CGFloat = min(size.width, size.height) * 0.45
            let innerR: CGFloat = outerR * 0.72
            let midR: CGFloat = (innerR + outerR) * 0.5

            let outerRect = CGRect(x: cx - outerR, y: cy - outerR, width: outerR * 2, height: outerR * 2)
            let innerRect = CGRect(x: cx - innerR, y: cy - innerR, width: innerR * 2, height: innerR * 2)
            ctx.stroke(Path(ellipseIn: outerRect), with: .color(palette.accentGold.opacity(0.6)), lineWidth: 1.5)
            ctx.stroke(Path(ellipseIn: innerRect), with: .color(palette.border), lineWidth: 1)

            for i in 0..<12 {
                let rad = Double(i) * 30.0 * AngleMath.deg2rad
                let c = CGFloat(cos(rad))
                let s = CGFloat(sin(rad))
                var p = Path()
                p.move(to: CGPoint(x: cx + innerR * c, y: cy - innerR * s))
                p.addLine(to: CGPoint(x: cx + outerR * c, y: cy - outerR * s))
                ctx.stroke(p, with: .color(palette.border), lineWidth: 1)
            }

            let dotColor = palette.engineColor(snap.engine).opacity(0.25)
            for g in snap.grahas {
                let rad = g.nirayanaLongitude * AngleMath.deg2rad
                let px: CGFloat = cx + midR * CGFloat(cos(rad))
                let py: CGFloat = cy - midR * CGFloat(sin(rad))
                let pt = CGPoint(x: px, y: py)
                let dotRect = CGRect(x: px - 10, y: py - 10, width: 20, height: 20)
                ctx.fill(Path(ellipseIn: dotRect), with: .color(dotColor))
                let label = Text(g.graha.glyph).font(.system(size: 11, weight: .bold)).foregroundStyle(palette.textPrimary)
                ctx.draw(label, at: pt)
            }
        }
    }
}
/// South-Indian Rāśi grid & North-Indian diamond chart.
private struct KundaliGridView: View {
    let grahas: [GrahaPosition]
    let lagnaLon: Double
    let isNavamsha: Bool
    let style: AppState.KundaliStyle
    let palette: ThemePalette

    private let southOrder: [[Int?]] = [
        [11, 0, 1, 2],
        [10, nil, nil, 3],
        [9, nil, nil, 4],
        [8, 7, 6, 5]
    ]

    var body: some View {
        let lagnaRashi = isNavamsha
            ? Int(AngleMath.normalize360(lagnaLon) / (30.0 / 9.0)) % 12
            : Int(AngleMath.normalize360(lagnaLon) / 30.0) % 12

        if style == .northIndian {
            NorthIndianDiamondChart(
                grahas: grahas,
                lagnaRashi: lagnaRashi,
                isNavamsha: isNavamsha,
                palette: palette
            )
        } else {
            VStack(spacing: 2) {
                ForEach(0..<4, id: \.self) { row in
                    HStack(spacing: 2) {
                        ForEach(0..<4, id: \.self) { col in
                            if let rIdx = southOrder[row][col] {
                                let rashi = Rashi(rawValue: rIdx)!
                                let occupants = grahas.filter {
                                    (isNavamsha ? $0.navamshaRashi.rawValue : $0.rashi.rawValue) == rIdx
                                }
                                let isLagna = rIdx == lagnaRashi
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(rashi.sanskritName.prefix(3))
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(palette.textSecondary)
                                        Spacer()
                                        if isLagna {
                                            Text("Lg").font(.system(size: 8, weight: .bold)).foregroundStyle(palette.accentSaffron)
                                        }
                                    }
                                    Text(occupants.map { $0.graha.shortCode + ($0.isRetrograde ? "*" : "") }.joined(separator: " "))
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundStyle(palette.accentGold)
                                    Spacer()
                                }
                                .padding(5)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(palette.surfaceElevated)
                                .overlay(Rectangle().strokeBorder(isLagna ? palette.accentSaffron : palette.border, lineWidth: isLagna ? 1.5 : 0.75))
                            } else {
                                Color.clear
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .background(palette.surface)
                            }
                        }
                    }
                }
            }
            .overlay {
                VStack(spacing: 2) {
                    Text(isNavamsha ? "NAVĀṀŚA (D9)" : "RĀŚI (D1)")
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .foregroundStyle(palette.accentGold)
                    Text("Lagna: \(Rashi(rawValue: lagnaRashi)?.sanskritName ?? "")")
                        .font(.caption2)
                        .foregroundStyle(palette.textSecondary)
                }
            }
        }
    }
}

private struct NorthIndianDiamondChart: View {
    let grahas: [GrahaPosition]
    let lagnaRashi: Int
    let isNavamsha: Bool
    let palette: ThemePalette

    /// Normalized center positions (0..1) for houses 1..12 in the classical diamond layout.
    private let houseCenters: [CGPoint] = [
        .init(x: 0.50, y: 0.25), .init(x: 0.25, y: 0.12), .init(x: 0.12, y: 0.25),
        .init(x: 0.25, y: 0.50), .init(x: 0.12, y: 0.75), .init(x: 0.25, y: 0.88),
        .init(x: 0.50, y: 0.75), .init(x: 0.75, y: 0.88), .init(x: 0.88, y: 0.75),
        .init(x: 0.75, y: 0.50), .init(x: 0.88, y: 0.25), .init(x: 0.75, y: 0.12)
    ]

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let rect = CGRect(x: 2, y: 2, width: w - 4, height: h - 4)
            ctx.fill(Path(rect), with: .color(palette.surfaceElevated))
            ctx.stroke(Path(rect), with: .color(palette.accentGold.opacity(0.65)), lineWidth: 1.5)

            var lines = Path()
            lines.move(to: .init(x: 2, y: 2)); lines.addLine(to: .init(x: w - 2, y: h - 2))
            lines.move(to: .init(x: w - 2, y: 2)); lines.addLine(to: .init(x: 2, y: h - 2))
            lines.move(to: .init(x: w / 2, y: 2)); lines.addLine(to: .init(x: w - 2, y: h / 2))
            lines.addLine(to: .init(x: w / 2, y: h - 2))
            lines.addLine(to: .init(x: 2, y: h / 2))
            lines.closeSubpath()
            ctx.stroke(lines, with: .color(palette.border.opacity(1.6)), lineWidth: 1.2)

            for house in 0..<12 {
                let rIdx = (lagnaRashi + house) % 12
                let pt = CGPoint(x: houseCenters[house].x * w, y: houseCenters[house].y * h)
                let occupants = grahas.filter {
                    (isNavamsha ? $0.navamshaRashi.rawValue : $0.rashi.rawValue) == rIdx
                }
                let text = "\(rIdx + 1)\n" + occupants.map { $0.graha.shortCode }.joined(separator: " ")
                ctx.draw(Text(text).font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(house == 0 ? palette.accentSaffron : palette.accentGold), at: pt)
            }
        }
    }
}
