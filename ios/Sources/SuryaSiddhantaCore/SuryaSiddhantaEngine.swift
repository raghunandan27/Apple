import Foundation

/// Traditional *Sūrya Siddhānta* astronomical engine (Madhyamādhikāra & Spaṣṭādhikāra).
/// Implements exact Mahāyuga ratios, pulsating Manda/Śīghra epicycles, the 4-step
/// iterative Tārāgraha correction (Ch. II, v.43–45), trepidation Ayanāṃśa (Ch. III, v.9–10),
/// and classical *Cara*-based sunrise/sunset anchored to the Ujjain prime meridian.
public enum SuryaSiddhantaEngine {

    // MARK: - Julian Day & Ahargaṇa

    /// Converts a Gregorian `Date` to Julian Day (UT).
    public static func julianDay(from date: Date) -> Double {
        return 2_440_587.5 + date.timeIntervalSince1970 / 86_400.0
    }

    public static func date(fromJulianDay jd: Double) -> Date {
        return Date(timeIntervalSince1970: (jd - 2_440_587.5) * 86_400.0)
    }

    /// Ahargaṇa: elapsed civil (Sāvana) days since Kali Yuga epoch at Ujjain midnight UT
    /// (Ardharātrika convention used by Sūrya Siddhānta), with *deśāntara* shift for local meridian.
    public static func ahargana(julianDay jd: Double, longitudeDeg: Double = SuryaSiddhantaConstants.ujjainLongitudeDeg) -> Double {
        let desantaraDays = (longitudeDeg - SuryaSiddhantaConstants.ujjainLongitudeDeg) / 360.0
        return (jd - SuryaSiddhantaConstants.kaliEpochJD_MidnightUjjainUT) + desantaraDays
    }

    /// Decimal Gregorian year from Julian Day.
    public static func decimalYear(fromJulianDay jd: Double) -> Double {
        return 2000.0 + (jd - 2_451_545.0) / 365.2425
    }

    // MARK: - Classical Trig Helper

    private static func ssSin(_ deg: Double, useTable: Bool) -> Double {
        useTable ? SuryaSiddhantaConstants.siddhantaSin(deg) : AngleMath.sinDeg(deg)
    }

    private static func ssCos(_ deg: Double, useTable: Bool) -> Double {
        useTable ? SuryaSiddhantaConstants.siddhantaSin(deg + 90.0) : AngleMath.cosDeg(deg)
    }

    // MARK: - Ayanāṃśa (Ch. III, v.9–10 Trepidation & Alternate Modes)

    public static func ayanamsa(julianDay jd: Double, mode: AyanamsaMode) -> Double {
        let year = decimalYear(fromJulianDay: jd)
        switch mode {
        case .suryaSiddhantaTrepidation:
            // Period = 7,200 years; triangle oscillation ±27° at 54″/year; zero at 499 CE (Kali 3600).
            let yearsSinceZero = year - SuryaSiddhantaConstants.ayanamsaZeroYearCE
            let period = 7_200.0
            var phase = yearsSinceZero.truncatingRemainder(dividingBy: period)
            if phase < 0 { phase += period }
            let rawDeg: Double
            if phase <= 1_800.0 {
                rawDeg = phase * (27.0 / 1_800.0)
            } else if phase <= 5_400.0 {
                rawDeg = 27.0 - (phase - 1_800.0) * (54.0 / 3_600.0)
            } else {
                rawDeg = -27.0 + (phase - 5_400.0) * (27.0 / 1_800.0)
            }
            return rawDeg
        case .lahiriChitrapaksha:
            let t = (jd - 2_451_545.0) / 36_525.0
            return 23.8570923 + 1.396971372 * t + 0.0003086 * t * t
        case .revatiPaksha:
            let t = (jd - 2_451_545.0) / 36_525.0
            return 19.65 + 1.396971 * t
        case .raman:
            let t = (jd - 2_451_545.0) / 36_525.0
            return 22.411944 + 1.396971 * t
        case .krishnamurti:
            let t = (jd - 2_451_545.0) / 36_525.0
            return 23.758056 + 1.396971 * t
        }
    }

    // MARK: - Mean Longitudes (Madhyama Graha)

    public static func meanLongitude(for graha: Graha, ahargana d: Double, applyBija: Bool) -> Double {
        let baseRev = SuryaSiddhantaConstants.mahayugaRevolutions[graha] ?? 0.0
        let bijaRev = applyBija ? (SuryaSiddhantaConstants.bijaRevCorrectionPerMahayuga[graha] ?? 0.0) : 0.0
        let totalRev = (baseRev + bijaRev) * d / SuryaSiddhantaConstants.mahayugaCivilDays
        var lon = AngleMath.normalize360(totalRev * 360.0)
        // At Kali Yuga start, Rāhu is at 180° (Libra 0°), all other mean planets at 0°.
        if graha == .rahu {
            lon = AngleMath.normalize360(180.0 + lon)
        } else if graha == .ketu {
            let rahu = meanLongitude(for: .rahu, ahargana: d, applyBija: applyBija)
            lon = AngleMath.normalize360(rahu + 180.0)
        }
        return lon
    }

    public static func sighroccaLongitude(for graha: Graha, ahargana d: Double, applyBija: Bool) -> Double {
        let baseRev = SuryaSiddhantaConstants.sighroccaMahayugaRevolutions[graha] ?? 4_320_000.0
        let bijaRev = applyBija ? (SuryaSiddhantaConstants.bijaSighraCorrectionPerMahayuga[graha] ?? 0.0) : 0.0
        let totalRev = (baseRev + bijaRev) * d / SuryaSiddhantaConstants.mahayugaCivilDays
        return AngleMath.normalize360(totalRev * 360.0)
    }

    public static func mandoccaLongitude(for graha: Graha, ahargana d: Double) -> Double {
        let epochDeg = SuryaSiddhantaConstants.kaliEpochMandoccaDeg[graha] ?? 0.0
        let revPerKalpa = SuryaSiddhantaConstants.mandoccaKalpaRevolutions[graha] ?? 0.0
        let kalpaCivilDays = SuryaSiddhantaConstants.mahayugaCivilDays * 1_000.0
        let advance = (revPerKalpa * d / kalpaCivilDays) * 360.0
        return AngleMath.normalize360(epochDeg + advance)
    }

    // MARK: - Dynamic Pulsating Epicycle & Equations (Ch. II, v.34–42)

    /// Computes *sphuṭa-paridhi* (interpolated epicycle circumference in degrees).
    public static func pulsatingParidhi(
        pair: SuryaSiddhantaConstants.EpicyclePair,
        kendraDeg: Double,
        useTable: Bool
    ) -> Double {
        let absSinBhuja = abs(ssSin(kendraDeg, useTable: useTable))
        // Even quadrant at 90°/270° (|sin| = 1), odd quadrant at 0°/180° (|sin| = 0).
        return pair.oddDeg + (pair.evenDeg - pair.oddDeg) * absSinBhuja
    }

    /// Manda-phala (equation of apsis) and Karṇa (hypotenuse).
    /// Convention: kendra = mandocca − planetMean.
    public static func computeMandaPhala(
        graha: Graha,
        planetLon: Double,
        mandoccaLon: Double,
        useTable: Bool
    ) -> (phalaDeg: Double, paridhi: Double, kendra: Double, karna: Double) {
        let kendra = AngleMath.normalize360(mandoccaLon - planetLon)
        let pair = SuryaSiddhantaConstants.mandaEpicycles[graha] ?? .init(evenDeg: 14, oddDeg: 14)
        let paridhi = pulsatingParidhi(pair: pair, kendraDeg: kendra, useTable: useTable)
        let bhuja = ssSin(kendra, useTable: useTable)
        let koti = ssCos(kendra, useTable: useTable)
        let rRatio = paridhi / 360.0
        let sinPhala = bhuja * rRatio
        // Classical correction yields positive longitude shift when kendra ∈ (0°, 180°).
        let phala = AngleMath.asinDeg(sinPhala)
        let karna = sqrt(pow(1.0 + rRatio * koti, 2) + pow(rRatio * bhuja, 2))
        return (phala, paridhi, kendra, karna)
    }

    /// Śīghra-phala (equation of conjunction) and Śīghra-karṇa.
    /// Convention: kendra = śīghrocca − planetLon.
    public static func computeSighraPhala(
        graha: Graha,
        planetLon: Double,
        sighroccaLon: Double,
        useTable: Bool
    ) -> (phalaDeg: Double, paridhi: Double, kendra: Double, karna: Double) {
        let kendra = AngleMath.normalize360(sighroccaLon - planetLon)
        let pair = SuryaSiddhantaConstants.sighraEpicycles[graha] ?? .init(evenDeg: 0, oddDeg: 0)
        let paridhi = pulsatingParidhi(pair: pair, kendraDeg: kendra, useTable: useTable)
        let rRatio = paridhi / 360.0
        let bhuja = ssSin(kendra, useTable: useTable)
        let koti = ssCos(kendra, useTable: useTable)
        let perp = rRatio * bhuja
        let base = 1.0 + rRatio * koti
        let karna = sqrt(base * base + perp * perp)
        let phala = AngleMath.atan2Deg(perp, base)
        return (phala, paridhi, kendra, karna)
    }

    // MARK: - True Position (Sphuṭa Graha) with 4-Step Iteration & Telemetry

    public static func truePosition(
        for graha: Graha,
        julianDay jd: Double,
        ayanamsaMode: AyanamsaMode = .suryaSiddhantaTrepidation,
        applyBija: Bool = false,
        useSineTable: Bool = true
    ) -> GrahaPosition {
        let lonNow = computeRawLongitudeAndEpicycle(
            graha: graha,
            julianDay: jd,
            applyBija: applyBija,
            useSineTable: useSineTable
        )
        let lonNext = computeRawLongitudeAndEpicycle(
            graha: graha,
            julianDay: jd + 0.05,
            applyBija: applyBija,
            useSineTable: useSineTable
        )
        let dailyMotion = AngleMath.signedDelta(lonNext.nirayana, lonNow.nirayana) / 0.05
        let ayan = ayanamsa(julianDay: jd, mode: ayanamsaMode)
        let sayana = AngleMath.normalize360(lonNow.nirayana + ayan)
        let lat = computeLatitude(for: graha, julianDay: jd, trueLon: lonNow.nirayana, useSineTable: useSineTable)
        let diam = SuryaSiddhantaConstants.meanDiameterArcMin[graha] ?? 0.0

        return GrahaPosition(
            graha: graha,
            engine: .suryaSiddhanta,
            nirayanaLongitude: lonNow.nirayana,
            sayanaLongitude: sayana,
            meanLongitude: lonNow.mean,
            latitude: lat,
            dailyMotion: dailyMotion,
            isRetrograde: dailyMotion < 0,
            angularDiameterArcMin: diam,
            epicycle: lonNow.telemetry
        )
    }

    private static func computeRawLongitudeAndEpicycle(
        graha: Graha,
        julianDay jd: Double,
        applyBija: Bool,
        useSineTable: Bool
    ) -> (nirayana: Double, mean: Double, telemetry: EpicycleTelemetry?) {
        let d = ahargana(julianDay: jd)
        let mean = meanLongitude(for: graha, ahargana: d, applyBija: applyBija)

        if graha == .rahu || graha == .ketu {
            return (mean, mean, nil)
        }

        let mandocca = mandoccaLongitude(for: graha, ahargana: d)

        if !graha.isTaraGraha {
            // Sun & Moon: single Manda operation (Ch. II, v.43)
            let m = computeMandaPhala(graha: graha, planetLon: mean, mandoccaLon: mandocca, useTable: useSineTable)
            let trueLon = AngleMath.normalize360(mean + m.phalaDeg)
            let step = EpicycleStep(
                id: 1,
                title: "Manda Operation",
                sanskritTerm: "मन्दकर्म (सकलम्)",
                inputLongitude: mean,
                kendra: m.kendra,
                epicycleCircumference: m.paridhi,
                fullCorrectionDeg: m.phalaDeg,
                appliedFraction: 1.0,
                outputLongitude: trueLon
            )
            let telemetry = EpicycleTelemetry(
                graha: graha,
                meanLongitude: mean,
                mandocca: mandocca,
                sighrocca: nil,
                mandaParidhi: m.paridhi,
                sighraParidhi: nil,
                mandaKendra: m.kendra,
                sighraKendra: nil,
                mandaPhala: m.phalaDeg,
                sighraPhala: nil,
                mandaKarna: m.karna,
                sighraKarna: nil,
                fourSteps: [step]
            )
            return (trueLon, mean, telemetry)
        }

        // Five Tārāgrahas: classical 4-step iterative procedure (Ch. II, v.43–44)
        let sighrocca = sighroccaLongitude(for: graha, ahargana: d, applyBija: applyBija)

        // Step 1: ½ Śīghra-phala applied to mean
        let s1 = computeSighraPhala(graha: graha, planetLon: mean, sighroccaLon: sighrocca, useTable: useSineTable)
        let l1 = AngleMath.normalize360(mean + 0.5 * s1.phalaDeg)

        // Step 2: ½ Manda-phala applied to l1
        let m2 = computeMandaPhala(graha: graha, planetLon: l1, mandoccaLon: mandocca, useTable: useSineTable)
        let l2 = AngleMath.normalize360(l1 + 0.5 * m2.phalaDeg)

        // Step 3: Full Manda-phala computed from l2, applied to ORIGINAL mean
        let m3 = computeMandaPhala(graha: graha, planetLon: l2, mandoccaLon: mandocca, useTable: useSineTable)
        let l3 = AngleMath.normalize360(mean + m3.phalaDeg)

        // Step 4: Full Śīghra-phala computed from l3, applied to l3 → True (Sphuṭa)
        let s4 = computeSighraPhala(graha: graha, planetLon: l3, sighroccaLon: sighrocca, useTable: useSineTable)
        let l4 = AngleMath.normalize360(l3 + s4.phalaDeg)

        let steps: [EpicycleStep] = [
            .init(id: 1, title: "Half Śīghra", sanskritTerm: "शीघ्रफलार्धम्",
                  inputLongitude: mean, kendra: s1.kendra, epicycleCircumference: s1.paridhi,
                  fullCorrectionDeg: s1.phalaDeg, appliedFraction: 0.5, outputLongitude: l1),
            .init(id: 2, title: "Half Manda", sanskritTerm: "मन्दफलार्धम्",
                  inputLongitude: l1, kendra: m2.kendra, epicycleCircumference: m2.paridhi,
                  fullCorrectionDeg: m2.phalaDeg, appliedFraction: 0.5, outputLongitude: l2),
            .init(id: 3, title: "Full Manda (from Mean)", sanskritTerm: "सकलमन्दम्",
                  inputLongitude: mean, kendra: m3.kendra, epicycleCircumference: m3.paridhi,
                  fullCorrectionDeg: m3.phalaDeg, appliedFraction: 1.0, outputLongitude: l3),
            .init(id: 4, title: "Full Śīghra → Sphuṭa", sanskritTerm: "सकलशीघ्रम्",
                  inputLongitude: l3, kendra: s4.kendra, epicycleCircumference: s4.paridhi,
                  fullCorrectionDeg: s4.phalaDeg, appliedFraction: 1.0, outputLongitude: l4)
        ]

        let telemetry = EpicycleTelemetry(
            graha: graha,
            meanLongitude: mean,
            mandocca: mandocca,
            sighrocca: sighrocca,
            mandaParidhi: m3.paridhi,
            sighraParidhi: s4.paridhi,
            mandaKendra: m3.kendra,
            sighraKendra: s4.kendra,
            mandaPhala: m3.phalaDeg,
            sighraPhala: s4.phalaDeg,
            mandaKarna: m3.karna,
            sighraKarna: s4.karna,
            fourSteps: steps
        )
        return (l4, mean, telemetry)
    }

    // MARK: - Geocentric Latitude (Vikṣepa, Ch. I, v.68–70)

    private static func computeLatitude(for graha: Graha, julianDay jd: Double, trueLon: Double, useSineTable: Bool) -> Double {
        let maxLat = SuryaSiddhantaConstants.maxLatitudeDeg[graha] ?? 0.0
        if maxLat == 0.0 { return 0.0 }
        let d = ahargana(julianDay: jd)
        let nodeLon: Double
        if graha == .moon {
            nodeLon = meanLongitude(for: .rahu, ahargana: d, applyBija: false)
        } else {
            let revRetro = SuryaSiddhantaConstants.nodeKalpaRevolutionsRetrograde[graha] ?? 0.0
            let kalpaCivilDays = SuryaSiddhantaConstants.mahayugaCivilDays * 1_000.0
            let epochNode: Double = [
                .mars: 40.14, .mercury: 20.88, .jupiter: 79.74, .venus: 60.03, .saturn: 100.62
            ][graha] ?? 0.0
            nodeLon = AngleMath.normalize360(epochNode - (revRetro * d / kalpaCivilDays) * 360.0)
        }
        return maxLat * ssSin(trueLon - nodeLon, useTable: useSineTable)
    }

    // MARK: - Classical Sunrise / Sunset (Cara & Deśāntara, Ch. III)

    public static func solarEvents(
        for date: Date,
        location: GeoLocation,
        ayanamsaMode: AyanamsaMode,
        applyBija: Bool
    ) -> SolarEvents {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = location.timeZone
        let startOfDay = cal.startOfDay(for: date)
        let noonLocal = startOfDay.addingTimeInterval(12.0 * 3600.0)
        let jdNoon = julianDay(from: noonLocal)

        let sunPos = truePosition(for: .sun, julianDay: jdNoon, ayanamsaMode: ayanamsaMode, applyBija: applyBija)
        let decl = AngleMath.asinDeg(
            AngleMath.sinDeg(SuryaSiddhantaConstants.obliquityDeg) * AngleMath.sinDeg(sunPos.sayanaLongitude)
        )

        // Cara (ascensional difference): sin(cara) = tan(lat) * tan(decl)
        let tanProd = AngleMath.tanDeg(location.latitude) * AngleMath.tanDeg(decl)
        let clamped = max(-0.999, min(0.999, tanProd))
        let caraDeg = AngleMath.asinDeg(clamped)
        let halfDayHours = 6.0 + caraDeg / 15.0

        // Classical local mean noon shift from timezone meridian
        let stdMeridian = location.utcOffsetHours * 15.0
        let lonCorrectionHours = (stdMeridian - location.longitude) / 15.0
        let solarNoon = startOfDay.addingTimeInterval((12.0 + lonCorrectionHours) * 3600.0)
        let sunrise = solarNoon.addingTimeInterval(-halfDayHours * 3600.0)
        let sunset = solarNoon.addingTimeInterval(halfDayHours * 3600.0)

        let dinamanaHours = 2.0 * halfDayHours
        let ratrimanaHours = 24.0 - dinamanaHours

        // Current solar altitude & azimuth using classical equatorial projection
        let hourAngleDeg = date.timeIntervalSince(solarNoon) / 3600.0 * 15.0
        let sinAlt = AngleMath.sinDeg(location.latitude) * AngleMath.sinDeg(decl)
            + AngleMath.cosDeg(location.latitude) * AngleMath.cosDeg(decl) * AngleMath.cosDeg(hourAngleDeg)
        let alt = AngleMath.asinDeg(sinAlt)
        let az = AngleMath.normalize360(AngleMath.atan2Deg(
            -AngleMath.sinDeg(hourAngleDeg) * AngleMath.cosDeg(decl),
            AngleMath.cosDeg(location.latitude) * AngleMath.sinDeg(decl)
                - AngleMath.sinDeg(location.latitude) * AngleMath.cosDeg(decl) * AngleMath.cosDeg(hourAngleDeg)
        ))
        let gnomonRatio: Double? = alt > 0.5 ? (1.0 / AngleMath.tanDeg(alt)) : nil

        return SolarEvents(
            sunrise: sunrise,
            sunset: sunset,
            solarNoon: solarNoon,
            dinamanaHours: dinamanaHours,
            ratrimanaHours: ratrimanaHours,
            dinamanaGhati: VedicTimeConverter.toGhati(hours: dinamanaHours),
            ratrimanaGhati: VedicTimeConverter.toGhati(hours: ratrimanaHours),
            sunDeclinationDeg: decl,
            equationOfTimeMin: 0.0,
            solarAltitudeNowDeg: alt,
            solarAzimuthNowDeg: az,
            gnomonShadowRatio: gnomonRatio
        )
    }

    public static func allPositions(
        julianDay jd: Double,
        ayanamsaMode: AyanamsaMode,
        applyBija: Bool,
        useSineTable: Bool = true
    ) -> [GrahaPosition] {
        Graha.allCases.map {
            truePosition(for: $0, julianDay: jd, ayanamsaMode: ayanamsaMode, applyBija: applyBija, useSineTable: useSineTable)
        }
    }
}
