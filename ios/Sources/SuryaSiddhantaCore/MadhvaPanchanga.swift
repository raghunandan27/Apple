import Foundation

/// Authentic **Mādhva (Dvaita / Udupi / Uttarādi Maṭha) Pañcāṅga Nirṇaya** engine.
/// Implements:
/// - **Amānta Cāndramāna** lunar month (ends on Amāvāsyā)
/// - **Aruṇodaya Kāla** = 4 Ghaṭīs (96 minutes) prior to local Sunrise (Sūryodaya)
/// - **Daśamī-Viddha** test at Aruṇodaya (rejects Viddha Ekādaśī and shifts fast to next day)
/// - **Hari Vāsara** = first quarter (1/4) of Dvādaśī tithi (prohibited for breaking fast)
/// - **Dvādaśī Pāraṇa Kāla** window (after Hari Vāsara ends, before Dvādaśī expires)
/// - **Dinatraya** (Daśamī, Ekādaśī, Dvādaśī) classification & 35-day scanner
public enum MadhvaPanchanga {

    public enum EkadashiStatus: String, Codable, Sendable {
        case shuddha = "Śuddha Ekādaśī (Upavāsa)"
        case dashamiViddha = "Daśamī-Viddha (Shift Fast to Next Day)"
        case mahadvadashi = "Mahādvādaśī / Unmīlanī (Observe Today)"
        case nonEkadashi = "Regular Day"

        public var kannadaLabel: String {
            switch self {
            case .shuddha: return "ಶುದ್ಧ ಏಕಾದಶೀ (ಉಪವಾಸ ದಿನ)"
            case .dashamiViddha: return "ದಶಮೀ ವಿದ್ಧ (ಉಪವಾಸವನ್ನು ಮರುದಿನ ಮಾಡಿ)"
            case .mahadvadashi: return "ಮಹಾದ್ವಾದಶೀ / ಶುದ್ಧ ಉಪವಾಸ"
            case .nonEkadashi: return "ಸಾಮಾನ್ಯ ದಿನ"
            }
        }
    }

    public struct EkadashiNirnaya: Identifiable, Codable, Sendable {
        public var id: String { "\(date.timeIntervalSince1970)-\(paksha)" }
        public let date: Date
        public let sunrise: Date
        public let arunodayaStart: Date
        public let paksha: String
        public let status: EkadashiStatus
        public let tithiAtArunodaya: Int // 1..30
        public let tithiAtSunrise: Int   // 1..30
        public let ekadashiStart: Date?
        public let ekadashiEnd: Date?
        public let dvadashiEnd: Date?
        public let hariVasaraEnd: Date?
        public let paranaStart: Date?
        public let paranaEnd: Date?
        public let noteEn: String
        public let noteKn: String
    }

    /// Computes exact **Aruṇodaya** window start (4 Ghaṭīs = 96 minutes before local Sunrise).
    public static func arunodayaStart(sunrise: Date) -> Date {
        sunrise.addingTimeInterval(-96.0 * 60.0)
    }

    /// Returns 1-based Tithi index (1..30) at any instant for the chosen engine.
    public static func tithiIndex(at date: Date, engine: CalculationEngine, applyBija: Bool) -> Int {
        let jd = SuryaSiddhantaEngine.julianDay(from: date)
        let diff: Double
        if engine == .drgganita {
            let s = DrgganitaEngine.truePosition(for: .sun, julianDay: jd).nirayanaLongitude
            let m = DrgganitaEngine.truePosition(for: .moon, julianDay: jd).nirayanaLongitude
            diff = AngleMath.normalize360(m - s)
        } else {
            let s = SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: jd, applyBija: applyBija).nirayanaLongitude
            let m = SuryaSiddhantaEngine.truePosition(for: .moon, julianDay: jd, applyBija: applyBija).nirayanaLongitude
            diff = AngleMath.normalize360(m - s)
        }
        return Int(diff / 12.0) % 30 + 1
    }

    /// Evaluates **Amānta Cāndramāna Māsa** (month name indexed by Sun's Rāśi at the next Amāvāsyā end).
    public static func amantaMasaIndex(at date: Date, engine: CalculationEngine, applyBija: Bool) -> Int {
        // Walk backwards up to 31 days to find the most recent Amāvāsyā→Pratipadā transition
        let effEngine: CalculationEngine = engine == .compare ? .suryaSiddhanta : engine
        var probe = date
        for _ in 0..<64 {
            let prev = probe.addingTimeInterval(-12.0 * 3600.0)
            let tCur = tithiIndex(at: probe, engine: effEngine, applyBija: applyBija)
            let tPrev = tithiIndex(at: prev, engine: effEngine, applyBija: applyBija)
            if tPrev == 30 && tCur != 30 {
                let jd = SuryaSiddhantaEngine.julianDay(from: probe)
                let sunLon = effEngine == .drgganita
                    ? DrgganitaEngine.truePosition(for: .sun, julianDay: jd).nirayanaLongitude
                    : SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: jd, applyBija: applyBija).nirayanaLongitude
                // Amānta month corresponds to the Rāśi the Sun occupies/enters right after Amāvāsyā
                return (Int(AngleMath.normalize360(sunLon) / 30.0) + 1) % 12
            }
            probe = prev
        }
        let jd = SuryaSiddhantaEngine.julianDay(from: date)
        let sunLon = effEngine == .drgganita
            ? DrgganitaEngine.truePosition(for: .sun, julianDay: jd).nirayanaLongitude
            : SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: jd, applyBija: applyBija).nirayanaLongitude
        return Int(AngleMath.normalize360(sunLon) / 30.0) % 12
    }

    /// Evaluates today's Mādhva Ekādaśī / Dinatraya status at a given location.
    public static func evaluateDay(
        date: Date,
        location: GeoLocation,
        engine: CalculationEngine = .suryaSiddhanta,
        applyBija: Bool = false
    ) -> EkadashiNirnaya? {
        let effEngine: CalculationEngine = engine == .compare ? .suryaSiddhanta : engine
        let solar = effEngine == .drgganita
            ? DrgganitaEngine.solarEvents(for: date, location: location)
            : SuryaSiddhantaEngine.solarEvents(for: date, location: location, ayanamsaMode: .suryaSiddhantaTrepidation, applyBija: applyBija)
        let arun = arunodayaStart(sunrise: solar.sunrise)
        let tArun = tithiIndex(at: arun, engine: effEngine, applyBija: applyBija)
        let tSr = tithiIndex(at: solar.sunrise, engine: effEngine, applyBija: applyBija)

        let isEkadashiOrDvadashi = (tSr == 11 || tSr == 26 || tSr == 12 || tSr == 27)
        if !isEkadashiOrDvadashi { return nil }

        let isShukla = tSr <= 15
        let paksha = isShukla ? "Śukla" : "Kṛṣṇa"
        let dashamiNum = isShukla ? 10 : 25
        let ekadashiNum = isShukla ? 11 : 26
        let dvadashiNum = isShukla ? 12 : 27

        let ekStart = findTransition(near: solar.sunrise, targetTithi: ekadashiNum, backwards: true, engine: effEngine, applyBija: applyBija)
        let ekEnd = findTransition(near: solar.sunrise, targetTithi: dvadashiNum, backwards: false, engine: effEngine, applyBija: applyBija)
        let dvEnd = ekEnd.flatMap { findTransition(near: $0.addingTimeInterval(3600), targetTithi: (dvadashiNum % 30) + 1, backwards: false, engine: effEngine, applyBija: applyBija) }

        var hariVasaraEnd: Date? = nil
        if let eEnd = ekEnd, let dEnd = dvEnd {
            let dvDur = dEnd.timeIntervalSince(eEnd)
            hariVasaraEnd = eEnd.addingTimeInterval(dvDur * 0.25)
        }

        // Next morning's sunrise for Pāraṇa window
        let nextSolar = effEngine == .drgganita
            ? DrgganitaEngine.solarEvents(for: date.addingTimeInterval(86_400), location: location)
            : SuryaSiddhantaEngine.solarEvents(for: date.addingTimeInterval(86_400), location: location, ayanamsaMode: .suryaSiddhantaTrepidation, applyBija: applyBija)

        var paranaStart: Date? = nil
        var paranaEnd: Date? = nil
        if let hv = hariVasaraEnd, let dEnd = dvEnd {
            paranaStart = max(nextSolar.sunrise, hv)
            paranaEnd = dEnd
        }

        if tSr == ekadashiNum {
            if tArun == dashamiNum {
                return EkadashiNirnaya(
                    date: date, sunrise: solar.sunrise, arunodayaStart: arun,
                    paksha: paksha, status: .dashamiViddha,
                    tithiAtArunodaya: tArun, tithiAtSunrise: tSr,
                    ekadashiStart: ekStart, ekadashiEnd: ekEnd, dvadashiEnd: dvEnd,
                    hariVasaraEnd: hariVasaraEnd, paranaStart: paranaStart, paranaEnd: paranaEnd,
                    noteEn: "Daśamī touches Aruṇodaya (4 Gh before sunrise). Per Mādhva tradition, avoid fasting today and observe Ekādaśī Upavāsa tomorrow.",
                    noteKn: "ಸೂರ್ಯೋದಯಕ್ಕೆ 4 ಘಟಿ ಮುನ್ನ ಅರುಣೋದಯದಲ್ಲಿ ದಶಮೀ ವೇಧ ಇದೆ. ಮಾಧ್ವ ಸಂಪ್ರದಾಯದಂತೆ ಇಂದು ಉಪವಾಸವಿಲ್ಲ; ಮರುದಿನ ದ್ವಾದಶಿಯಂದು ಉಪವಾಸ ಮಾಡಿ."
                )
            } else {
                return EkadashiNirnaya(
                    date: date, sunrise: solar.sunrise, arunodayaStart: arun,
                    paksha: paksha, status: .shuddha,
                    tithiAtArunodaya: tArun, tithiAtSunrise: tSr,
                    ekadashiStart: ekStart, ekadashiEnd: ekEnd, dvadashiEnd: dvEnd,
                    hariVasaraEnd: hariVasaraEnd, paranaStart: paranaStart, paranaEnd: paranaEnd,
                    noteEn: "Śuddha (pure) Ekādaśī at Aruṇodaya & Sunrise. Observe Upavāsa today; break fast tomorrow during Pāraṇa after Hari Vāsara ends.",
                    noteKn: "ಅರುಣೋದಯ ಮತ್ತು ಸೂರ್ಯೋದಯದಲ್ಲಿ ಶುದ್ಧ ಏಕಾದಶೀ ಇದೆ. ಇಂದು ಉಪವಾಸ ಆಚರಿಸಿ; ಮರುದಿನ ಹರಿವಾಸರ ಮುಗಿದ ಬಳಿಕ ಪಾರಣೆ ಮಾಡಿ."
                )
            }
        } else if tSr == dvadashiNum {
            // Check if yesterday was Daśamī-viddha
            let prevSolar = effEngine == .drgganita
                ? DrgganitaEngine.solarEvents(for: date.addingTimeInterval(-86_400), location: location)
                : SuryaSiddhantaEngine.solarEvents(for: date.addingTimeInterval(-86_400), location: location, ayanamsaMode: .suryaSiddhantaTrepidation, applyBija: applyBija)
            let prevArunTithi = tithiIndex(at: arunodayaStart(sunrise: prevSolar.sunrise), engine: effEngine, applyBija: applyBija)
            if prevArunTithi == dashamiNum || tArun == ekadashiNum {
                return EkadashiNirnaya(
                    date: date, sunrise: solar.sunrise, arunodayaStart: arun,
                    paksha: paksha, status: .mahadvadashi,
                    tithiAtArunodaya: tArun, tithiAtSunrise: tSr,
                    ekadashiStart: ekStart, ekadashiEnd: ekEnd, dvadashiEnd: dvEnd,
                    hariVasaraEnd: hariVasaraEnd, paranaStart: paranaStart, paranaEnd: paranaEnd,
                    noteEn: "Previous Ekādaśī was Daśamī-viddha; Mādhva Upavāsa shifts to this Dvādaśī (Mahādvādaśī).",
                    noteKn: "ಹಿಂದಿನ ಏಕಾದಶೀ ದಶಮೀ ವಿದ್ಧವಾಗಿದ್ದರಿಂದ, ಮಾಧ್ವ ಉಪವಾಸವನ್ನು ಈ ದ್ವಾದಶಿಯಂದು (ಮಹಾದ್ವಾದಶೀ) ಆಚರಿಸಬೇಕು."
                )
            }
        }
        return nil
    }

    /// Scans the next `days` (default 35) for all upcoming Mādhva Ekādaśī & Mahādvādaśī determinations.
    public static func upcomingEkadashis(
        from startDate: Date,
        days: Int = 35,
        location: GeoLocation,
        engine: CalculationEngine = .suryaSiddhanta,
        applyBija: Bool = false
    ) -> [EkadashiNirnaya] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = location.timeZone
        let base = cal.startOfDay(for: startDate).addingTimeInterval(12 * 3600)
        var results: [EkadashiNirnaya] = []
        for offset in 0..<days {
            let d = base.addingTimeInterval(Double(offset) * 86_400)
            if let n = evaluateDay(date: d, location: location, engine: engine, applyBija: applyBija) {
                if n.status != .dashamiViddha || results.last?.date != d {
                    results.append(n)
                }
            }
        }
        return results
    }

    private static func findTransition(
        near start: Date,
        targetTithi: Int,
        backwards: Bool,
        engine: CalculationEngine,
        applyBija: Bool
    ) -> Date? {
        let dir: Double = backwards ? -1.0 : 1.0
        var probe = start
        let startT = tithiIndex(at: start, engine: engine, applyBija: applyBija)
        if !backwards && startT == targetTithi { return start }
        for _ in 0..<96 {
            let next = probe.addingTimeInterval(dir * 30.0 * 60.0)
            let nt = tithiIndex(at: next, engine: engine, applyBija: applyBija)
            if (!backwards && nt == targetTithi) || (backwards && nt != targetTithi) {
                var lo = backwards ? next : probe
                var hi = backwards ? probe : next
                for _ in 0..<12 {
                    let mid = lo.addingTimeInterval(hi.timeIntervalSince(lo) * 0.5)
                    let mt = tithiIndex(at: mid, engine: engine, applyBija: applyBija)
                    if backwards {
                        if mt == targetTithi { hi = mid } else { lo = mid }
                    } else {
                        if mt == targetTithi { hi = mid } else { lo = mid }
                    }
                }
                return hi
            }
            probe = next
        }
        return nil
    }
}
