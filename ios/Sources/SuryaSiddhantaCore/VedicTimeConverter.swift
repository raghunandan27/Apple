import Foundation

/// Bidirectional traditional Vedic time converter based on *Sūrya Siddhānta* Ch. I, v.11–13:
/// - 1 Civil Day (Ahorātra) = 60 Ghaṭīs (Nāḍikās) = 24 Hours
/// - 1 Ghaṭī (Nāḍī) = 60 Vighaṭīs (Palas / Vināḍīs) = 24 Minutes
/// - 1 Vighaṭī (Pala) = 60 Vipalas (Tatparas) = 24 Seconds
/// - 1 Prāṇa (Asu) = 4 Seconds (6 Prāṇas = 1 Vighaṭī)
/// - 1 Muhūrta = 2 Ghaṭīs = 48 Minutes
/// - 1 Horā = 2.5 Ghaṭīs = 60 Minutes
/// - 1 Prahara (Yāma) = 7.5 Ghaṭīs = 3 Hours
public enum VedicTimeConverter {

    public static let secondsPerDay: Double = 86_400.0
    public static let ghatisPerDay: Double = 60.0
    public static let secondsPerGhati: Double = 1_440.0   // 24 minutes
    public static let secondsPerVighati: Double = 24.0    // 24 seconds
    public static let secondsPerVipala: Double = 0.4      // 400 milliseconds
    public static let secondsPerPrana: Double = 4.0       // 1 respiration

    // MARK: - Pure Duration Conversions

    /// Converts Hours, Minutes, Seconds → Ghaṭī, Vighaṭī, Vipala.
    public static func toGhati(hours: Double, minutes: Double = 0, seconds: Double = 0) -> GhatiTime {
        let totalSec = hours * 3600.0 + minutes * 60.0 + seconds
        return secondsToGhati(totalSec)
    }

    /// Converts total seconds → Ghaṭī, Vighaṭī, Vipala.
    public static func secondsToGhati(_ totalSeconds: Double) -> GhatiTime {
        let isNeg = totalSeconds < 0
        var rem = abs(totalSeconds)
        let gh = Int(rem / secondsPerGhati)
        rem -= Double(gh) * secondsPerGhati
        let vg = Int(rem / secondsPerVighati)
        rem -= Double(vg) * secondsPerVighati
        var vp = rem / secondsPerVipala
        if vp >= 59.995 {
            vp = 0
            if vg + 1 >= 60 {
                return GhatiTime(ghati: gh + 1, vighati: 0, vipala: 0, isNegative: isNeg)
            }
            return GhatiTime(ghati: gh, vighati: vg + 1, vipala: 0, isNegative: isNeg)
        }
        return GhatiTime(ghati: gh, vighati: vg, vipala: vp, isNegative: isNeg)
    }

    /// Converts Ghaṭī, Vighaṭī, Vipala → (hours, minutes, seconds).
    public static func toHMS(ghati: Double, vighati: Double = 0, vipala: Double = 0) -> (hours: Int, minutes: Int, seconds: Double, totalSeconds: Double) {
        let totalSec = ghati * secondsPerGhati + vighati * secondsPerVighati + vipala * secondsPerVipala
        return secondsToHMS(totalSec)
    }

    public static func toHMS(_ ghatiTime: GhatiTime) -> (hours: Int, minutes: Int, seconds: Double, totalSeconds: Double) {
        let sign = ghatiTime.isNegative ? -1.0 : 1.0
        let totalSec = sign * (Double(ghatiTime.ghati) * secondsPerGhati + Double(ghatiTime.vighati) * secondsPerVighati + ghatiTime.vipala * secondsPerVipala)
        return secondsToHMS(totalSec)
    }

    public static func secondsToHMS(_ totalSeconds: Double) -> (hours: Int, minutes: Int, seconds: Double, totalSeconds: Double) {
        let absSec = abs(totalSeconds)
        let h = Int(absSec / 3600.0)
        let remAfterH = absSec - Double(h) * 3600.0
        let m = Int(remAfterH / 60.0)
        var s = remAfterH - Double(m) * 60.0
        if s >= 59.995 {
            s = 0
            if m + 1 >= 60 {
                return (h + 1, 0, 0, totalSeconds)
            }
            return (h, m + 1, 0, totalSeconds)
        }
        return (h, m, s, totalSeconds)
    }

    public static func formatHMS(totalSeconds: Double) -> String {
        let sign = totalSeconds < 0 ? "−" : ""
        let c = secondsToHMS(totalSeconds)
        return String(format: "%@%02dh %02dm %04.1fs", sign, c.hours, c.minutes, c.seconds)
    }

    // MARK: - Sūryodaya-Anchored (Iṣṭakāla) Conversions

    /// Computes Iṣṭakāla (elapsed Ghaṭī–Vighaṭī–Vipala since local Sunrise).
    /// If `target` precedes `sunrise` on the same civil day, wraps cleanly forward from previous day's sunrise (adds 24h).
    public static func istakala(at target: Date, since sunrise: Date) -> GhatiTime {
        var delta = target.timeIntervalSince(sunrise)
        while delta < 0 { delta += secondsPerDay }
        while delta >= secondsPerDay { delta -= secondsPerDay }
        return secondsToGhati(delta)
    }

    /// Converts an Iṣṭakāla (Ghaṭī–Vighaṭī–Vipala after local Sunrise) → absolute `Date`.
    public static func dateFromIstakala(_ ghati: GhatiTime, sunrise: Date) -> Date {
        let hms = toHMS(ghati)
        return sunrise.addingTimeInterval(hms.totalSeconds)
    }

    /// Returns secondary Vedic units corresponding to a duration in seconds.
    public struct UnitBreakdown: Sendable {
        public let pranas: Double
        public let tatparas: Double
        public let ghatisDecimal: Double
        public let muhurtas: Double
        public let horas: Double
        public let praharas: Double
        public let days: Double
    }

    public static func breakdown(totalSeconds: Double) -> UnitBreakdown {
        UnitBreakdown(
            pranas: totalSeconds / secondsPerPrana,
            tatparas: totalSeconds / (secondsPerVipala / 60.0),
            ghatisDecimal: totalSeconds / secondsPerGhati,
            muhurtas: totalSeconds / (2.0 * secondsPerGhati),
            horas: totalSeconds / 3600.0,
            praharas: totalSeconds / 10_800.0,
            days: totalSeconds / secondsPerDay
        )
    }

    /// Quick-reference presets matching classical Jyotiṣa & temple timing.
    public struct Preset: Identifiable, Sendable {
        public let id: String
        public let title: String
        public let sanskrit: String
        public let ghati: Double
        public let vighati: Double
        public let description: String
    }

    public static let presets: [Preset] = [
        .init(id: "prana", title: "1 Prāṇa (Asu)", sanskrit: "प्राणः", ghati: 0, vighati: 1.0 / 6.0, description: "1 breath / 4 seconds"),
        .init(id: "vighati", title: "1 Vighaṭī (Pala)", sanskrit: "विघटी / पलम्", ghati: 0, vighati: 1, description: "24 seconds (6 prāṇas)"),
        .init(id: "ghati", title: "1 Ghaṭī (Nāḍī)", sanskrit: "घटी / नाडिका", ghati: 1, vighati: 0, description: "24 minutes (60 palas)"),
        .init(id: "muhurta", title: "1 Muhūrta", sanskrit: "मुहूर्तः", ghati: 2, vighati: 0, description: "48 minutes (1/30 day)"),
        .init(id: "hora", title: "1 Horā", sanskrit: "होरा", ghati: 2, vighati: 30, description: "60 minutes (1 hour)"),
        .init(id: "prahara", title: "1 Prahara (Yāma)", sanskrit: "प्रहरः / यामः", ghati: 7, vighati: 30, description: "3 hours (1/8 day)"),
        .init(id: "ardharatra", title: "Half Day (Dinārdha)", sanskrit: "दिनार्धम्", ghati: 15, vighati: 0, description: "6 hours (midday from sunrise)"),
        .init(id: "dinamana", title: "Equinox Dinamāna", sanskrit: "समदिनमानम्", ghati: 30, vighati: 0, description: "12 hours (daylight)"),
        .init(id: "ahoratra", title: "1 Ahorātra (Day)", sanskrit: "अहोरात्रम्", ghati: 60, vighati: 0, description: "24 hours (full sāvana day)")
    ]
}
