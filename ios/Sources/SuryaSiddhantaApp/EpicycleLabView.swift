import SwiftUI
import Charts
import SuryaSiddhantaCore

struct EpicycleLabView: View {
    @Environment(AppState.self) private var state
    @State private var isPlaying = false
    @State private var simOffsetDays: Double = 0.0

    var body: some View {
        @Bindable var bindable = state
        let palette = state.palette
        let simDate = state.selectedDate.addingTimeInterval(simOffsetDays * 86_400.0)
        let ssJD = SuryaSiddhantaEngine.julianDay(from: simDate)
        let focusGraha = state.selectedGrahaForLab == .rahu || state.selectedGrahaForLab == .ketu
            ? .mars : state.selectedGrahaForLab
        let ssPos = SuryaSiddhantaEngine.truePosition(
            for: focusGraha,
            julianDay: ssJD,
            ayanamsaMode: state.ssAyanamsa,
            applyBija: state.applyBija,
            useSineTable: state.useSineTable
        )
        let drkPos = DrgganitaEngine.truePosition(
            for: focusGraha,
            julianDay: ssJD,
            ayanamsaMode: state.drkAyanamsa
        )
        let allSS = SuryaSiddhantaEngine.allPositions(
            julianDay: ssJD,
            ayanamsaMode: state.ssAyanamsa,
            applyBija: state.applyBija,
            useSineTable: state.useSineTable
        )
        let allDrk = DrgganitaEngine.allPositions(julianDay: ssJD, ayanamsaMode: state.drkAyanamsa)

        ScrollView {
            VStack(spacing: 14) {
                // Planet Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach([Graha.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]) { g in
                            let active = focusGraha == g
                            Button {
                                bindable.selectedGrahaForLab = g
                            } label: {
                                HStack(spacing: 4) {
                                    Text(g.glyph)
                                    Text(g.sanskritName).font(.caption.weight(.semibold))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(active ? palette.accentSaffron : palette.surfaceElevated))
                                .foregroundStyle(active ? .black : palette.textPrimary)
                            }
                        }
                    }
                }

                // Live Pulsating Epicycle Canvas
                VStack(spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(focusGraha.sanskritName) • Manda & Śīghra Epicycle")
                                .font(.system(size: 14, weight: .bold, design: .serif))
                                .foregroundStyle(palette.textPrimary)
                            Text("Simulated Date: \(state.formattedDate(simDate))")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(palette.textSecondary)
                        }
                        Spacer()
                        if ssPos.isRetrograde {
                            Text("VAKRI (R)")
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(palette.accentAlert.opacity(0.2)))
                                .foregroundStyle(palette.accentAlert)
                        }
                    }

                    EpicycleCanvas(telemetry: ssPos.epicycle, palette: palette, drkLon: drkPos.nirayanaLongitude, ssLon: ssPos.nirayanaLongitude)
                        .frame(height: 250)

                    HStack(spacing: 10) {
                        Button {
                            isPlaying.toggle()
                        } label: {
                            Label(isPlaying ? "Pause" : "Animate", systemImage: isPlaying ? "pause.fill" : "play.fill")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(palette.accentGold))
                                .foregroundStyle(.black)
                        }
                        Slider(value: $simOffsetDays, in: -365...365)
                            .tint(palette.accentSaffron)
                        Button("0d") { simOffsetDays = 0 }
                            .font(.caption.monospaced())
                            .foregroundStyle(palette.textSecondary)
                    }
                }
                .astrolabeCard(palette: palette)

                // Four-Step Iterative Breakdown (Ch. II, v.43–44)
                if let tele = ssPos.epicycle {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sphuṭa Derivation (Sūrya Siddhānta Ch. II, v.43–44)")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .foregroundStyle(palette.textPrimary)
                        ForEach(tele.fourSteps) { step in
                            HStack {
                                Text("\(step.id)")
                                    .font(.caption2.bold())
                                    .frame(width: 20, height: 20)
                                    .background(Circle().fill(palette.accentSaffron.opacity(0.2)))
                                    .foregroundStyle(palette.accentSaffron)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(step.title).font(.caption.weight(.semibold)).foregroundStyle(palette.textPrimary)
                                    Text(String(format: "Paridhi %.2f° • Kendra %.1f°", step.epicycleCircumference, step.kendra))
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(palette.textSecondary)
                                }
                                Spacer()
                                Text(DMSAngle(decimalDegrees: step.outputLongitude).formattedShort)
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(palette.accentGold)
                            }
                        }
                    }
                    .astrolabeCard(palette: palette)
                }

                // Navagraha Table (with SS vs Dṛk delta)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Navagraha Sphuṭa Table")
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)

                    ForEach(Array(zip(allSS, allDrk)), id: \.0.id) { s, d in
                        let shown = state.selectedEngine == .drgganita ? d : s
                        let delta = AngleMath.signedDelta(s.nirayanaLongitude, d.nirayanaLongitude)
                        HStack {
                            Text(shown.graha.glyph)
                                .font(.title3)
                                .frame(width: 26)
                                .foregroundStyle(palette.accentGold)
                            VStack(alignment: .leading, spacing: 1) {
                                HStack(spacing: 4) {
                                    Text(shown.graha.sanskritName)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(palette.textPrimary)
                                    if shown.isRetrograde {
                                        Text("R").font(.system(size: 9, weight: .bold)).foregroundStyle(palette.accentAlert)
                                    }
                                }
                                Text("\(shown.rashi.sanskritName) • \(shown.nakshatraName) P\(shown.nakshatraPada)")
                                    .font(.caption2)
                                    .foregroundStyle(palette.textSecondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 1) {
                                Text(DMSAngle(decimalDegrees: shown.degreeInRashi).formattedShort)
                                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(palette.textPrimary)
                                Text(String(format: "Δ %+.2f° (SS−Dṛk)", delta))
                                    .font(.system(size: 9, design: .monospaced))
                                    .foregroundStyle(abs(delta) < 1.0 ? palette.accentGood : palette.accentDrk)
                            }
                        }
                        if s.graha != .ketu {
                            Divider().overlay(palette.border)
                        }
                    }
                }
                .astrolabeCard(palette: palette)

                // Swift Charts Delta Visualizer
                VStack(alignment: .leading, spacing: 8) {
                    Text("Engine Variance (Sūrya Siddhānta − Dṛggaṇita)")
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .foregroundStyle(palette.textPrimary)
                    Chart {
                        ForEach(Array(zip(allSS, allDrk)), id: \.0.id) { s, d in
                            let delta = AngleMath.signedDelta(s.nirayanaLongitude, d.nirayanaLongitude)
                            BarMark(
                                x: .value("Graha", s.graha.shortCode),
                                y: .value("Delta°", delta)
                            )
                            .foregroundStyle(delta >= 0 ? palette.accentSaffron : palette.accentDrk)
                        }
                    }
                    .frame(height: 150)
                }
                .astrolabeCard(palette: palette)
            }
            .padding(14)
        }
        .background(palette.background)
        .task(id: isPlaying) {
            while isPlaying && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 50_000_000)
                simOffsetDays += 1.0
                if simOffsetDays > 365 { simOffsetDays = -365 }
            }
        }
    }
}

private struct EpicycleCanvas: View {
    let telemetry: EpicycleTelemetry?
    let palette: ThemePalette
    let drkLon: Double
    let ssLon: Double

    var body: some View {
        Canvas { ctx, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let deferentR = min(size.width, size.height) * 0.34

            // Deferent circle (Kakṣyā)
            let defRect = CGRect(x: center.x - deferentR, y: center.y - deferentR, width: deferentR * 2, height: deferentR * 2)
            ctx.stroke(Path(ellipseIn: defRect), with: .color(palette.border.opacity(1.8)), lineWidth: 1.5)

            // Earth at center
            ctx.fill(Path(ellipseIn: CGRect(x: center.x - 5, y: center.y - 5, width: 10, height: 10)),
                     with: .color(palette.accentDrk))

            guard let tele = telemetry else { return }

            // Mean planet point on deferent
            let mRad = tele.meanLongitude * AngleMath.deg2rad
            let meanPt = CGPoint(x: center.x + deferentR * cos(mRad), y: center.y - deferentR * sin(mRad))

            // Draw radial arm
            var arm = Path()
            arm.move(to: center)
            arm.addLine(to: meanPt)
            ctx.stroke(arm, with: .color(palette.textSecondary.opacity(0.45)), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

            // Pulsating Manda Epicycle
            let mandaR = max(10, deferentR * (tele.mandaParidhi / 360.0))
            let mandaRect = CGRect(x: meanPt.x - mandaR, y: meanPt.y - mandaR, width: mandaR * 2, height: mandaR * 2)
            ctx.stroke(Path(ellipseIn: mandaRect), with: .color(palette.accentSaffron), lineWidth: 2)

            // Optional Śīghra Epicycle
            if let sPar = tele.sighraParidhi {
                let sR = max(14, deferentR * min(0.75, sPar / 360.0))
                let sRect = CGRect(x: meanPt.x - sR, y: meanPt.y - sR, width: sR * 2, height: sR * 2)
                ctx.stroke(Path(ellipseIn: sRect), with: .color(palette.accentGold.opacity(0.75)), style: StrokeStyle(lineWidth: 1.5, dash: [5, 3]))
            }

            // True Sūrya Siddhānta direction
            let ssRad = ssLon * AngleMath.deg2rad
            let ssPt = CGPoint(x: center.x + deferentR * 1.12 * cos(ssRad), y: center.y - deferentR * 1.12 * sin(ssRad))
            var ssLine = Path()
            ssLine.move(to: center)
            ssLine.addLine(to: ssPt)
            ctx.stroke(ssLine, with: .color(palette.accentSaffron), lineWidth: 2)
            ctx.fill(Path(ellipseIn: CGRect(x: ssPt.x - 5, y: ssPt.y - 5, width: 10, height: 10)), with: .color(palette.accentSaffron))

            // True Dṛggaṇita comparison ray
            let drkRad = drkLon * AngleMath.deg2rad
            let drkPt = CGPoint(x: center.x + deferentR * 1.12 * cos(drkRad), y: center.y - deferentR * 1.12 * sin(drkRad))
            ctx.fill(Path(ellipseIn: CGRect(x: drkPt.x - 4, y: drkPt.y - 4, width: 8, height: 8)), with: .color(palette.accentDrk))
        }
    }
}
