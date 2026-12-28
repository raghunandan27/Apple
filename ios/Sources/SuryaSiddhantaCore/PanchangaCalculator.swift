import Foundation

/// Unified high-level facade that computes complete Pañcāṅga, Lagna, Horā, special Muhūrta
/// windows, side-by-side **Sūrya Siddhānta ⇄ Dṛggaṇita** deltas, and Solar/Lunar eclipses.
public enum PanchangaCalculator {

    // MARK: - Main Snapshot Builder

    public static func snapshot(
        date: Date,
        location: GeoLocation,
        engine: CalculationEngine,
        ayanamsaMode: AyanamsaMode? = nil,
        applyBija: Bool = false,
        useSineTable: Bool = true
    ) -> PanchangaSnapshot {
        let effectiveEngine: CalculationEngine = (engine == .compare) ? .suryaSiddhanta : engine
        let effectiveAyanamsa = ayanamsaMode ?? (effectiveEngine == .suryaSiddhanta ? .suryaSiddhantaTrepidation : .lahiriChitrapaksha)
        let jd = SuryaSiddhantaEngine.julianDay(from: date)

        let solar: SolarEvents
        let grahas: [GrahaPosition]
        let ayanDeg: Double

        if effectiveEngine == .suryaSiddhanta {
            solar = SuryaSiddhantaEngine.solarEvents(for: date, location: location, ayanamsaMode: effectiveAyanamsa, applyBija: applyBija)
            grahas = SuryaSiddhantaEngine.allPositions(julianDay: jd, ayanamsaMode: effectiveAyanamsa, applyBija: applyBija, useSineTable: useSineTable)
            ayanDeg = SuryaSiddhantaEngine.ayanamsa(julianDay: jd, mode: effectiveAyanamsa)
        } else {
            solar = DrgganitaEngine.solarEvents(for: date, location: location)
            grahas = DrgganitaEngine.allPositions(julianDay: jd, ayanamsaMode: effectiveAyanamsa)
            ayanDeg = DrgganitaEngine.ayanamsa(julianDay: jd, mode: effectiveAyanamsa)
        }

        let sunPos = grahas.first(where: { $0.graha == .sun })!
        let moonPos = grahas.first(where: { $0.graha == .moon })!

        // Helper functions for end-time root finding
        func sunMoonAt(_ tDate: Date) -> (sun: Double, moon: Double) {
            let tjd = SuryaSiddhantaEngine.julianDay(from: tDate)
            if effectiveEngine == .suryaSiddhanta {
                return (
                    SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: tjd, ayanamsaMode: effectiveAyanamsa, applyBija: applyBija, useSineTable: useSineTable).nirayanaLongitude,
                    SuryaSiddhantaEngine.truePosition(for: .moon, julianDay: tjd, ayanamsaMode: effectiveAyanamsa, applyBija: applyBija, useSineTable: useSineTable).nirayanaLongitude
                )
            } else {
                return (
                    DrgganitaEngine.truePosition(for: .sun, julianDay: tjd, ayanamsaMode: effectiveAyanamsa).nirayanaLongitude,
                    DrgganitaEngine.truePosition(for: .moon, julianDay: tjd, ayanamsaMode: effectiveAyanamsa).nirayanaLongitude
                )
            }
        }

        // Tithi (each 12° of Moon − Sun)
        let diffNow = AngleMath.normalize360(moonPos.nirayanaLongitude - sunPos.nirayanaLongitude)
        let tithiIdx = Int(diffNow / 12.0) % 30
        let tithiProg = (diffNow.truncatingRemainder(dividingBy: 12.0)) / 12.0
        let isShukla = tithiIdx < 15
        let tithiNamePair = tithiIdx == 14
            ? SuryaSiddhantaConstants.tithiNames[14]
            : (tithiIdx == 29 ? SuryaSiddhantaConstants.tithiNames[15] : SuryaSiddhantaConstants.tithiNames[tithiIdx % 15])
        let tithiEnd = findBoundaryDate(
            start: date,
            maxHours: 32,
            currentIndex: tithiIdx,
            valueFn: { d in
                let sm = sunMoonAt(d)
                return Int(AngleMath.normalize360(sm.moon - sm.sun) / 12.0) % 30
            }
        )
        let tithiLimb = PanchangaLimb(
            index: tithiIdx + 1,
            name: "\(isShukla ? "Śukla" : "Kṛṣṇa") \(tithiNamePair.0)",
            sanskrit: "\(isShukla ? "शुक्लपक्षः" : "कृष्णपक्षः") • \(tithiNamePair.1)",
            secondaryLabel: isShukla ? "Waxing Fortnight" : "Waning Fortnight",
            progress: tithiProg,
            endDate: tithiEnd,
            endGhati: tithiEnd.map { VedicTimeConverter.istakala(at: $0, since: solar.sunrise) }
        )

        // Nakṣatra (each 13°20′ = 360/27 of Moon longitude)
        let nakSpan = 360.0 / 27.0
        let nakIdx = Int(moonPos.nirayanaLongitude / nakSpan) % 27
        let nakProg = moonPos.nirayanaLongitude.truncatingRemainder(dividingBy: nakSpan) / nakSpan
        let nakMeta = SuryaSiddhantaConstants.nakshatras[nakIdx]
        let pada = Int(nakProg * 4.0) + 1
        let nakEnd = findBoundaryDate(
            start: date,
            maxHours: 34,
            currentIndex: nakIdx,
            valueFn: { d in
                Int(sunMoonAt(d).moon / nakSpan) % 27
            }
        )
        let nakLimb = PanchangaLimb(
            index: nakIdx + 1,
            name: "\(nakMeta.name) (Pada \(pada))",
            sanskrit: nakMeta.devanagari,
            secondaryLabel: "Lord: \(nakMeta.ruler.sanskritName) • Deity: \(nakMeta.deity)",
            progress: nakProg,
            endDate: nakEnd,
            endGhati: nakEnd.map { VedicTimeConverter.istakala(at: $0, since: solar.sunrise) }
        )

        // Yoga (each 13°20′ of Sun + Moon)
        let yogaSum = AngleMath.normalize360(sunPos.nirayanaLongitude + moonPos.nirayanaLongitude)
        let yogaIdx = Int(yogaSum / nakSpan) % 27
        let yogaProg = yogaSum.truncatingRemainder(dividingBy: nakSpan) / nakSpan
        let yogaPair = SuryaSiddhantaConstants.yogaNames[yogaIdx]
        let yogaEnd = findBoundaryDate(
            start: date,
            maxHours: 32,
            currentIndex: yogaIdx,
            valueFn: { d in
                let sm = sunMoonAt(d)
                return Int(AngleMath.normalize360(sm.sun + sm.moon) / nakSpan) % 27
            }
        )
        let yogaLimb = PanchangaLimb(
            index: yogaIdx + 1,
            name: yogaPair.0,
            sanskrit: yogaPair.1,
            secondaryLabel: (yogaIdx == 16 || yogaIdx == 26) ? "Inauspicious Mahāpāta" : "Nitya Yoga",
            progress: yogaProg,
            endDate: yogaEnd,
            endGhati: yogaEnd.map { VedicTimeConverter.istakala(at: $0, since: solar.sunrise) }
        )

        // Karaṇa (each 6° of Moon − Sun → 60 half-tithis)
        let karIdx60 = Int(diffNow / 6.0) % 60
        let karProg = diffNow.truncatingRemainder(dividingBy: 6.0) / 6.0
        let karPair: (String, String)
        if karIdx60 == 0 {
            karPair = SuryaSiddhantaConstants.fixedKaranas[3] // Kiṃstughna
        } else if karIdx60 >= 57 {
            karPair = SuryaSiddhantaConstants.fixedKaranas[karIdx60 - 57] // Śakuni, Catuṣpāda, Nāga
        } else {
            karPair = SuryaSiddhantaConstants.movableKaranas[(karIdx60 - 1) % 7]
        }
        let karEnd = findBoundaryDate(
            start: date,
            maxHours: 18,
            currentIndex: karIdx60,
            valueFn: { d in
                let sm = sunMoonAt(d)
                return Int(AngleMath.normalize360(sm.moon - sm.sun) / 6.0) % 60
            }
        )
        let karLimb = PanchangaLimb(
            index: karIdx60 + 1,
            name: karPair.0,
            sanskrit: karPair.1,
            secondaryLabel: (karIdx60 == 0 || karIdx60 >= 57) ? "Fixed (Sthira) Karaṇa" : "Movable (Cara) Karaṇa",
            progress: karProg,
            endDate: karEnd,
            endGhati: karEnd.map { VedicTimeConverter.istakala(at: $0, since: solar.sunrise) }
        )

        // Vāra (Vedic weekday begins at local sunrise)
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = location.timeZone
        let effectiveDayDate = date < solar.sunrise ? date.addingTimeInterval(-86_400) : date
        let weekday = cal.component(.weekday, from: effectiveDayDate) - 1 // 0=Sun..6=Sat
        let varaMeta = SuryaSiddhantaConstants.varas[weekday]

        // Saṃkalpa Metadata
        let ahargana = SuryaSiddhantaEngine.ahargana(julianDay: jd, longitudeDeg: location.longitude)
        let decYear = SuryaSiddhantaEngine.decimalYear(fromJulianDay: jd)
        let kaliYears = Int(floor(decYear + 3101.0))
        let shakaYear = Int(floor(decYear - 78.25))
        let vikramaYear = Int(floor(decYear + 56.75))
        let samvatsaraIdx = ((shakaYear + 11) % 60 + 60) % 60
        let sunNir = sunPos.nirayanaLongitude
        let ayana = (sunNir >= 270.0 || sunNir < 90.0) ? "Uttarāyaṇa (Northward)" : "Dakṣiṇāyaṇa (Southward)"
        let rtuIdx = Int(AngleMath.normalize360(sunPos.nirayanaLongitude + 30.0) / 60.0) % 6
        let masaIdx = Int(AngleMath.normalize360(sunPos.nirayanaLongitude) / 30.0) % 12

        let samkalpa = SamkalpaInfo(
            kaliElapsedYears: kaliYears,
            shakaYear: shakaYear,
            vikramaYear: vikramaYear,
            samvatsaraName: SuryaSiddhantaConstants.samvatsaras[samvatsaraIdx],
            ayana: ayana,
            rtu: SuryaSiddhantaConstants.rtus[rtuIdx],
            masa: SuryaSiddhantaConstants.masas[masaIdx],
            paksha: isShukla ? "Śukla Pakṣa" : "Kṛṣṇa Pakṣa",
            ahargana: ahargana
        )

        // Special windows: Rāhu Kāla, Yamagaṇḍa, Gulika, Abhijit, Brahma Muhūrta
        let windows = buildSpecialWindows(solar: solar, weekdayIndex: weekday)
        let horas = buildHoras(solar: solar, weekdayIndex: weekday)
        let lagna = computeLagna(date: date, location: location, ayanamsaDeg: ayanDeg, engine: effectiveEngine)
        let moonPhase = (1.0 - AngleMath.cosDeg(diffNow)) / 2.0
        let vyatipataWarning = (yogaIdx == 16)
            ? "Vyatīpāta Yoga active — traditional texts recommend contemplation & charity over new ventures."
            : ((yogaIdx == 26) ? "Vaidhṛti Yoga active — Sun & Moon share equal declination magnitude." : nil)

        return PanchangaSnapshot(
            date: date,
            julianDay: jd,
            location: location,
            engine: effectiveEngine,
            ayanamsaMode: effectiveAyanamsa,
            ayanamsaDegrees: ayanDeg,
            bijaApplied: applyBija,
            samkalpa: samkalpa,
            solar: solar,
            currentIstakala: VedicTimeConverter.istakala(at: date, since: solar.sunrise),
            tithi: tithiLimb,
            varaName: varaMeta.name,
            varaSanskrit: varaMeta.sanskrit,
            varaRuler: varaMeta.ruler,
            nakshatra: nakLimb,
            yoga: yogaLimb,
            karana: karLimb,
            moonPhaseFraction: moonPhase,
            grahas: grahas,
            lagnaLongitude: lagna,
            specialWindows: windows,
            horas: horas,
            vyatipataWarning: vyatipataWarning
        )
    }

    // MARK: - Dual Side-by-Side Comparison

    public static func compare(
        date: Date,
        location: GeoLocation,
        ssAyanamsa: AyanamsaMode = .suryaSiddhantaTrepidation,
        drkAyanamsa: AyanamsaMode = .lahiriChitrapaksha,
        applyBija: Bool = false,
        useSineTable: Bool = true
    ) -> ComparisonSnapshot {
        let ss = snapshot(date: date, location: location, engine: .suryaSiddhanta, ayanamsaMode: ssAyanamsa, applyBija: applyBija, useSineTable: useSineTable)
        let drk = snapshot(date: date, location: location, engine: .drgganita, ayanamsaMode: drkAyanamsa, applyBija: false, useSineTable: false)

        var deltas: [Graha: Double] = [:]
        for g in Graha.allCases {
            if let sPos = ss.grahas.first(where: { $0.graha == g }),
               let dPos = drk.grahas.first(where: { $0.graha == g }) {
                deltas[g] = AngleMath.signedDelta(sPos.nirayanaLongitude, dPos.nirayanaLongitude)
            }
        }
        let tithiDelta: Double?
        if let se = ss.tithi.endDate, let de = drk.tithi.endDate {
            tithiDelta = se.timeIntervalSince(de) / 60.0
        } else {
            tithiDelta = nil
        }

        return ComparisonSnapshot(
            suryaSiddhanta: ss,
            drgganita: drk,
            ayanamsaDeltaArcMin: (ss.ayanamsaDegrees - drk.ayanamsaDegrees) * 60.0,
            sunriseDeltaMinutes: ss.solar.sunrise.timeIntervalSince(drk.solar.sunrise) / 60.0,
            tithiEndDeltaMinutes: tithiDelta,
            grahaDeltasDeg: deltas
        )
    }

    // MARK: - Eclipse Finder (Sūrya & Candra Grahaṇa, Ch. IV–V)

    public static func findEclipses(
        from startDate: Date,
        years: Double = 2.0,
        engine: CalculationEngine = .suryaSiddhanta,
        applyBija: Bool = false
    ) -> [EclipseEvent] {
        let effEngine: CalculationEngine = (engine == .compare) ? .suryaSiddhanta : engine
        let startJD = SuryaSiddhantaEngine.julianDay(from: startDate)
        let endJD = startJD + years * 365.25
        var events: [EclipseEvent] = []

        func elong(_ jd: Double) -> Double {
            if effEngine == .suryaSiddhanta {
                let s = SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: jd, applyBija: applyBija).nirayanaLongitude
                let m = SuryaSiddhantaEngine.truePosition(for: .moon, julianDay: jd, applyBija: applyBija).nirayanaLongitude
                return AngleMath.signedDelta(m, s)
            } else {
                let s = DrgganitaEngine.truePosition(for: .sun, julianDay: jd).nirayanaLongitude
                let m = DrgganitaEngine.truePosition(for: .moon, julianDay: jd).nirayanaLongitude
                return AngleMath.signedDelta(m, s)
            }
        }

        // Step every 0.5 days looking for New Moon (0°) and Full Moon (±180°) crossings
        var jd = startJD
        var prevEl = elong(jd)
        while jd < endJD {
            jd += 0.5
            let curEl = elong(jd)

            let isNewMoon = prevEl < 0 && curEl >= 0
            let isFullMoon = (prevEl > 90 && curEl < -90) || (prevEl < -90 && curEl > 90)

            if isNewMoon || isFullMoon {
                // Refine syzygy instant via bisection
                var lo = jd - 0.5
                var hi = jd
                let targetSolar = isNewMoon
                for _ in 0..<18 {
                    let mid = 0.5 * (lo + hi)
                    let mEl = elong(mid)
                    let distMid = targetSolar ? mEl : AngleMath.signedDelta(mEl, 180.0)
                    let distLo = targetSolar ? elong(lo) : AngleMath.signedDelta(elong(lo), 180.0)
                    if (distLo < 0 && distMid < 0) || (distLo > 0 && distMid > 0) {
                        lo = mid
                    } else {
                        hi = mid
                    }
                }
                let exactJD = 0.5 * (lo + hi)
                let sunPos: GrahaPosition
                let moonPos: GrahaPosition
                let rahuLon: Double
                if effEngine == .suryaSiddhanta {
                    sunPos = SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: exactJD, applyBija: applyBija)
                    moonPos = SuryaSiddhantaEngine.truePosition(for: .moon, julianDay: exactJD, applyBija: applyBija)
                    rahuLon = SuryaSiddhantaEngine.truePosition(for: .rahu, julianDay: exactJD, applyBija: applyBija).nirayanaLongitude
                } else {
                    sunPos = DrgganitaEngine.truePosition(for: .sun, julianDay: exactJD)
                    moonPos = DrgganitaEngine.truePosition(for: .moon, julianDay: exactJD)
                    rahuLon = DrgganitaEngine.truePosition(for: .rahu, julianDay: exactJD).nirayanaLongitude
                }

                let sepRahu = abs(AngleMath.signedDelta(moonPos.nirayanaLongitude, rahuLon))
                let sepKetu = abs(AngleMath.signedDelta(moonPos.nirayanaLongitude, AngleMath.normalize360(rahuLon + 180.0)))
                let nodeSep = min(sepRahu, sepKetu)

                let latAbs = abs(moonPos.latitude)
                if targetSolar && nodeSep <= 18.2 {
                    let threshold = 1.56
                    if latAbs < threshold {
                        let mag = max(0.05, (threshold - latAbs) / 0.53)
                        let halfDurMin = 155.0 * sqrt(max(0.04, 1.0 - pow(latAbs / threshold, 2)))
                        let madhya = SuryaSiddhantaEngine.date(fromJulianDay: exactJD)
                        let kind: EclipseKind = mag >= 0.96 ? .solarTotal : .solarPartial
                        events.append(EclipseEvent(
                            id: String(format: "sol-%.2f-%@", exactJD, effEngine.rawValue),
                            kind: kind,
                            isSolar: true,
                            engine: effEngine,
                            sparsha: madhya.addingTimeInterval(-halfDurMin * 60.0),
                            madhya: madhya,
                            moksha: madhya.addingTimeInterval(halfDurMin * 60.0),
                            magnitude: min(1.06, mag),
                            nodeSeparationDeg: nodeSep,
                            durationMinutes: halfDurMin * 2.0,
                            sunLongitude: sunPos.nirayanaLongitude,
                            moonLongitude: moonPos.nirayanaLongitude,
                            moonLatitudeDeg: moonPos.latitude,
                            summaryNote: "New Moon near node (\(String(format: "%.1f°", nodeSep))) — Moon obscures solar disk."
                        ))
                    }
                } else if !targetSolar && nodeSep <= 12.2 {
                    let umbraLim = 0.98
                    let penumbraLim = 1.52
                    if latAbs < penumbraLim {
                        let isUmbral = latAbs < umbraLim
                        let mag = isUmbral ? (umbraLim - latAbs) / 0.53 : (penumbraLim - latAbs) / 0.54
                        let halfDurMin = 135.0 * sqrt(max(0.04, 1.0 - pow(latAbs / penumbraLim, 2)))
                        let madhya = SuryaSiddhantaEngine.date(fromJulianDay: exactJD)
                        let kind: EclipseKind = mag >= 1.0 ? .lunarTotal : (isUmbral ? .lunarPartial : .lunarPenumbral)
                        events.append(EclipseEvent(
                            id: String(format: "lun-%.2f-%@", exactJD, effEngine.rawValue),
                            kind: kind,
                            isSolar: false,
                            engine: effEngine,
                            sparsha: madhya.addingTimeInterval(-halfDurMin * 60.0),
                            madhya: madhya,
                            moksha: madhya.addingTimeInterval(halfDurMin * 60.0),
                            magnitude: min(1.85, max(0.05, mag)),
                            nodeSeparationDeg: nodeSep,
                            durationMinutes: halfDurMin * 2.0,
                            sunLongitude: sunPos.nirayanaLongitude,
                            moonLongitude: moonPos.nirayanaLongitude,
                            moonLatitudeDeg: moonPos.latitude,
                            summaryNote: "Full Moon enters Earth's Bhūcchāyā shadow (\(String(format: "%.1f°", nodeSep)) from node)."
                        ))
                    }
                }
            }
            prevEl = curEl
        }
        return events
    }

    // MARK: - Helpers

    private static func findBoundaryDate(
        start: Date,
        maxHours: Double,
        currentIndex: Int,
        valueFn: (Date) -> Int
    ) -> Date? {
        let stepMin: Double = 30.0
        var elapsedMin: Double = stepMin
        while elapsedMin <= maxHours * 60.0 {
            let probe = start.addingTimeInterval(elapsedMin * 60.0)
            if valueFn(probe) != currentIndex {
                var lo = start.addingTimeInterval((elapsedMin - stepMin) * 60.0)
                var hi = probe
                for _ in 0..<14 {
                    let mid = lo.addingTimeInterval(hi.timeIntervalSince(lo) * 0.5)
                    if valueFn(mid) == currentIndex {
                        lo = mid
                    } else {
                        hi = mid
                    }
                }
                return hi
            }
            elapsedMin += stepMin
        }
        return nil
    }

    private static func buildSpecialWindows(solar: SolarEvents, weekdayIndex: Int) -> [TimeWindow] {
        let dayDur = solar.sunset.timeIntervalSince(solar.sunrise)
        let part = dayDur / 8.0

        // Classical 8-part daytime indices (1-based: Sun..Sat)
        let rahuIdx = [8, 2, 7, 5, 6, 4, 3][weekdayIndex] - 1
        let yamaIdx = [5, 4, 3, 2, 1, 7, 6][weekdayIndex] - 1
        let guliIdx = [7, 6, 5, 4, 3, 2, 1][weekdayIndex] - 1

        func makeWindow(_ name: String, _ sanskrit: String, start: Date, end: Date, good: Bool) -> TimeWindow {
            TimeWindow(
                name: name,
                sanskrit: sanskrit,
                start: start,
                end: end,
                startGhati: VedicTimeConverter.istakala(at: start, since: solar.sunrise),
                endGhati: VedicTimeConverter.istakala(at: end, since: solar.sunrise),
                isAuspicious: good
            )
        }

        let muhurta = dayDur / 15.0
        return [
            makeWindow("Brahma Muhūrta", "ब्रह्ममुहूर्तः",
                       start: solar.sunrise.addingTimeInterval(-96.0 * 60.0),
                       end: solar.sunrise.addingTimeInterval(-48.0 * 60.0), good: true),
            makeWindow("Abhijit Muhūrta", "अभिजित् मुहूर्तः",
                       start: solar.solarNoon.addingTimeInterval(-muhurta * 0.5),
                       end: solar.solarNoon.addingTimeInterval(muhurta * 0.5), good: true),
            makeWindow("Rāhu Kāla", "राहुकालः",
                       start: solar.sunrise.addingTimeInterval(Double(rahuIdx) * part),
                       end: solar.sunrise.addingTimeInterval(Double(rahuIdx + 1) * part), good: false),
            makeWindow("Yamagaṇḍa", "यमगण्डः",
                       start: solar.sunrise.addingTimeInterval(Double(yamaIdx) * part),
                       end: solar.sunrise.addingTimeInterval(Double(yamaIdx + 1) * part), good: false),
            makeWindow("Gulika Kāla", "गुलिककालः",
                       start: solar.sunrise.addingTimeInterval(Double(guliIdx) * part),
                       end: solar.sunrise.addingTimeInterval(Double(guliIdx + 1) * part), good: false),
            makeWindow("Pradoṣa Kāla", "प्रदोषकालः",
                       start: solar.sunset,
                       end: solar.sunset.addingTimeInterval(72.0 * 60.0), good: true)
        ]
    }

    private static func buildHoras(solar: SolarEvents, weekdayIndex: Int) -> [HoraEntry] {
        let chaldeanOrder: [Graha] = [.sun, .venus, .mercury, .moon, .saturn, .jupiter, .mars]
        let dayRuler = SuryaSiddhantaConstants.varas[weekdayIndex].ruler
        let startIdx = chaldeanOrder.firstIndex(of: dayRuler) ?? 0
        let dayHora = solar.sunset.timeIntervalSince(solar.sunrise) / 12.0
        let nightHora = (86_400.0 - solar.sunset.timeIntervalSince(solar.sunrise)) / 12.0

        var entries: [HoraEntry] = []
        for i in 0..<24 {
            let ruler = chaldeanOrder[(startIdx + i) % 7]
            let isDay = i < 12
            let s = isDay
                ? solar.sunrise.addingTimeInterval(Double(i) * dayHora)
                : solar.sunset.addingTimeInterval(Double(i - 12) * nightHora)
            let e = isDay ? s.addingTimeInterval(dayHora) : s.addingTimeInterval(nightHora)
            entries.append(HoraEntry(id: i, ruler: ruler, start: s, end: e, isDay: isDay))
        }
        return entries
    }

    private static func computeLagna(date: Date, location: GeoLocation, ayanamsaDeg: Double, engine: CalculationEngine) -> Double {
        let jd = SuryaSiddhantaEngine.julianDay(from: date)
        let t = DrgganitaEngine.julianCenturiesJ2000(jd: jd)
        let gmst = AngleMath.normalize360(280.46061837 + 360.98564736629 * (jd - 2_451_545.0) + 0.000387933 * t * t)
        let lst = AngleMath.normalize360(gmst + location.longitude)
        let eps = engine == .suryaSiddhanta ? SuryaSiddhantaConstants.obliquityDeg : DrgganitaEngine.obliquityDeg(jd: jd)
        let num = AngleMath.cosDeg(lst)
        let den = -(AngleMath.sinDeg(lst) * AngleMath.cosDeg(eps) + AngleMath.tanDeg(location.latitude) * AngleMath.sinDeg(eps))
        let ascSayana = AngleMath.normalize360(AngleMath.atan2Deg(num, den))
        return AngleMath.normalize360(ascSayana - ayanamsaDeg)
    }
}
