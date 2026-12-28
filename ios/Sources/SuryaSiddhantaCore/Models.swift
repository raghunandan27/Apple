import Foundation

// MARK: - Core Calculation Systems

/// Primary astronomical engine selection allowing seamless switching between
/// classical Sūrya Siddhānta, modern observational Dṛggaṇita (Dṛk), and dual comparison.
public enum CalculationEngine: String, CaseIterable, Identifiable, Codable, Sendable {
    case suryaSiddhanta = "surya_siddhanta"
    case drgganita = "drgganita"
    case compare = "compare"

    public var id: String { rawValue }

    public var shortTitle: String {
        switch self {
        case .suryaSiddhanta: return "Sūrya Siddhānta"
        case .drgganita: return "Dṛggaṇita"
        case .compare: return "Compare"
        }
    }

    public var sanskritTitle: String {
        switch self {
        case .suryaSiddhanta: return "सूर्यसिद्धान्तः"
        case .drgganita: return "दृग्गणितम्"
        case .compare: return "तुलना"
        }
    }

    public var subtitle: String {
        switch self {
        case .suryaSiddhanta: return "Traditional Mahāyuga Epicyclic Model"
        case .drgganita: return "Modern Observational (VSOP87 / ELP2000)"
        case .compare: return "Side-by-Side Δ Delta Workbench"
        }
    }
}

/// Traditional & modern Ayanāṃśa conventions (equinoctial offset between Sāyana and Nirayana).
public enum AyanamsaMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case suryaSiddhantaTrepidation = "ss_trepidation"
    case lahiriChitrapaksha = "lahiri"
    case revatiPaksha = "revati"
    case raman = "raman"
    case krishnamurti = "kp"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .suryaSiddhantaTrepidation: return "Sūrya Siddhānta (±27°)"
        case .lahiriChitrapaksha: return "Lahiri (Chitrapakṣa)"
        case .revatiPaksha: return "Revatī Pakṣa (ζ Piscium)"
        case .raman: return "B.V. Raman"
        case .krishnamurti: return "Krishnamurti (KP)"
        }
    }

    public var sanskritName: String {
        switch self {
        case .suryaSiddhantaTrepidation: return "अयनचलनम्"
        case .lahiriChitrapaksha: return "चित्रपक्षः"
        case .revatiPaksha: return "रेवतीपक्षः"
        case .raman: return "रामनायनांशः"
        case .krishnamurti: return "कृष्णमूर्तिपद्धतिः"
        }
    }
}

/// Classical planets (Navagraha) used in Sūrya Siddhānta & Dṛggaṇita.
public enum Graha: String, CaseIterable, Identifiable, Codable, Sendable {
    case sun, moon, mars, mercury, jupiter, venus, saturn, rahu, ketu

    public var id: String { rawValue }

    public var englishName: String {
        switch self {
        case .sun: return "Sun"
        case .moon: return "Moon"
        case .mars: return "Mars"
        case .mercury: return "Mercury"
        case .jupiter: return "Jupiter"
        case .venus: return "Venus"
        case .saturn: return "Saturn"
        case .rahu: return "Rāhu"
        case .ketu: return "Ketu"
        }
    }

    public var sanskritName: String {
        switch self {
        case .sun: return "Sūrya"
        case .moon: return "Candra"
        case .mars: return "Maṅgala"
        case .mercury: return "Budha"
        case .jupiter: return "Bṛhaspati"
        case .venus: return "Śukra"
        case .saturn: return "Śani"
        case .rahu: return "Rāhu"
        case .ketu: return "Ketu"
        }
    }

    public var devanagari: String {
        switch self {
        case .sun: return "सूर्यः"
        case .moon: return "चन्द्रः"
        case .mars: return "मङ्गलः"
        case .mercury: return "बुधः"
        case .jupiter: return "बृहस्पतिः"
        case .venus: return "शुक्रः"
        case .saturn: return "शनिः"
        case .rahu: return "राहुः"
        case .ketu: return "केतुः"
        }
    }

    public var glyph: String {
        switch self {
        case .sun: return "☉"
        case .moon: return "☽"
        case .mars: return "♂"
        case .mercury: return "☿"
        case .jupiter: return "♃"
        case .venus: return "♀"
        case .saturn: return "♄"
        case .rahu: return "☊"
        case .ketu: return "☋"
        }
    }

    public var shortCode: String {
        switch self {
        case .sun: return "Su"
        case .moon: return "Mo"
        case .mars: return "Ma"
        case .mercury: return "Me"
        case .jupiter: return "Ju"
        case .venus: return "Ve"
        case .saturn: return "Sa"
        case .rahu: return "Ra"
        case .ketu: return "Ke"
        }
    }

    public var isTaraGraha: Bool {
        switch self {
        case .mars, .mercury, .jupiter, .venus, .saturn: return true
        default: return false
        }
    }

    public var isInnerPlanet: Bool {
        self == .mercury || self == .venus
    }
}

/// Twelve sidereal zodiac signs (Rāśi).
public enum Rashi: Int, CaseIterable, Identifiable, Codable, Sendable {
    case mesha = 0, vrishabha, mithuna, karkataka, simha, kanya
    case tula, vrishchika, dhanu, makara, kumbha, meena

    public var id: Int { rawValue }

    public var sanskritName: String {
        ["Meṣa", "Vṛṣabha", "Mithuna", "Karkaṭaka", "Siṃha", "Kanyā",
         "Tulā", "Vṛścika", "Dhanu", "Makara", "Kumbha", "Mīna"][rawValue]
    }

    public var devanagari: String {
        ["मेषः", "वृषभः", "मिथुनम्", "कर्कटकः", "सिंहः", "कन्या",
         "तुला", "वृश्चिकः", "धनुः", "मकरः", "कुम्भः", "मीनः"][rawValue]
    }

    public var englishName: String {
        ["Aries", "Taurus", "Gemini", "Cancer", "Leo", "Virgo",
         "Libra", "Scorpio", "Sagittarius", "Capricorn", "Aquarius", "Pisces"][rawValue]
    }

    public var ruler: Graha {
        [.mars, .venus, .mercury, .moon, .sun, .mercury,
         .venus, .mars, .jupiter, .saturn, .saturn, .jupiter][rawValue]
    }
}

// MARK: - Angle Formatting Helpers

public struct DMSAngle: Codable, Hashable, Sendable {
    public let degrees: Int
    public let minutes: Int
    public let seconds: Double
    public let isNegative: Bool

    public init(decimalDegrees: Double) {
        self.isNegative = decimalDegrees < 0
        let absDeg = abs(decimalDegrees)
        let d = Int(absDeg)
        let remMin = (absDeg - Double(d)) * 60.0
        let m = Int(remMin)
        let s = (remMin - Double(m)) * 60.0
        if s >= 59.995 {
            if m + 1 >= 60 {
                self.degrees = d + 1
                self.minutes = 0
            } else {
                self.degrees = d
                self.minutes = m + 1
            }
            self.seconds = 0
        } else {
            self.degrees = d
            self.minutes = m
            self.seconds = s
        }
    }

    public var formatted: String {
        let sign = isNegative ? "−" : ""
        return String(format: "%@%02d° %02d′ %04.1f″", sign, degrees, minutes, seconds)
    }

    public var formattedShort: String {
        let sign = isNegative ? "−" : ""
        return String(format: "%@%d° %02d′", sign, degrees, minutes)
    }
}

public enum AngleMath {
    public static let deg2rad = Double.pi / 180.0
    public static let rad2deg = 180.0 / Double.pi

    public static func normalize360(_ angle: Double) -> Double {
        let r = angle.truncatingRemainder(dividingBy: 360.0)
        return r < 0 ? r + 360.0 : r
    }

    public static func signedDelta(_ a: Double, _ b: Double) -> Double {
        var d = (a - b).truncatingRemainder(dividingBy: 360.0)
        if d > 180.0 { d -= 360.0 }
        if d < -180.0 { d += 360.0 }
        return d
    }

    public static func sinDeg(_ deg: Double) -> Double { sin(deg * deg2rad) }
    public static func cosDeg(_ deg: Double) -> Double { cos(deg * deg2rad) }
    public static func tanDeg(_ deg: Double) -> Double { tan(deg * deg2rad) }
    public static func asinDeg(_ x: Double) -> Double { asin(max(-1.0, min(1.0, x))) * rad2deg }
    public static func acosDeg(_ x: Double) -> Double { acos(max(-1.0, min(1.0, x))) * rad2deg }
    public static func atan2Deg(_ y: Double, _ x: Double) -> Double { atan2(y, x) * rad2deg }
}

// MARK: - Epicycle Telemetry (For Live Pulsating Visualizer)

public struct EpicycleStep: Identifiable, Codable, Sendable {
    public let id: Int
    public let title: String
    public let sanskritTerm: String
    public let inputLongitude: Double
    public let kendra: Double
    public let epicycleCircumference: Double
    public let fullCorrectionDeg: Double
    public let appliedFraction: Double
    public let outputLongitude: Double
}

public struct EpicycleTelemetry: Codable, Sendable {
    public let graha: Graha
    public let meanLongitude: Double
    public let mandocca: Double
    public let sighrocca: Double?
    public let mandaParidhi: Double
    public let sighraParidhi: Double?
    public let mandaKendra: Double
    public let sighraKendra: Double?
    public let mandaPhala: Double
    public let sighraPhala: Double?
    public let mandaKarna: Double
    public let sighraKarna: Double?
    public let fourSteps: [EpicycleStep]
}

// MARK: - Graha Position Result

public struct GrahaPosition: Identifiable, Codable, Sendable {
    public var id: Graha { graha }
    public let graha: Graha
    public let engine: CalculationEngine
    /// True sidereal (Nirayana) longitude in [0, 360)
    public let nirayanaLongitude: Double
    /// True tropical (Sāyana) longitude in [0, 360)
    public let sayanaLongitude: Double
    /// Mean (Madhyama) longitude in [0, 360)
    public let meanLongitude: Double
    /// Geocentric ecliptic latitude (Vikṣepa) in degrees
    public let latitude: Double
    /// Apparent daily speed (Gati) in deg/day
    public let dailyMotion: Double
    /// True if retrograde (Vakri)
    public let isRetrograde: Bool
    /// Apparent angular diameter (Bimba) in arcminutes
    public let angularDiameterArcMin: Double
    /// Optional epicycle diagnostics (populated for Sūrya Siddhānta)
    public let epicycle: EpicycleTelemetry?

    public var rashi: Rashi {
        Rashi(rawValue: Int(AngleMath.normalize360(nirayanaLongitude) / 30.0) % 12) ?? .mesha
    }

    public var degreeInRashi: Double {
        AngleMath.normalize360(nirayanaLongitude).truncatingRemainder(dividingBy: 30.0)
    }

    public var navamshaRashi: Rashi {
        let navIndex = Int(AngleMath.normalize360(nirayanaLongitude) / (30.0 / 9.0)) % 12
        return Rashi(rawValue: navIndex) ?? .mesha
    }

    public var nakshatraIndex: Int {
        Int(AngleMath.normalize360(nirayanaLongitude) / (360.0 / 27.0)) % 27
    }

    public var nakshatraName: String {
        SuryaSiddhantaConstants.nakshatras[nakshatraIndex].name
    }

    public var nakshatraPada: Int {
        let rem = AngleMath.normalize360(nirayanaLongitude).truncatingRemainder(dividingBy: 360.0 / 27.0)
        return Int(rem / (360.0 / 108.0)) + 1
    }
}

// MARK: - Pañcāṅga Limbs & Time Windows

public struct PanchangaLimb: Codable, Sendable {
    public let index: Int
    public let name: String
    public let sanskrit: String
    public let secondaryLabel: String
    public let progress: Double // 0.0 to 1.0
    public let endDate: Date?
    public let endGhati: GhatiTime?
}

public struct TimeWindow: Identifiable, Codable, Sendable {
    public var id: String { name }
    public let name: String
    public let sanskrit: String
    public let start: Date
    public let end: Date
    public let startGhati: GhatiTime
    public let endGhati: GhatiTime
    public let isAuspicious: Bool
}

public struct HoraEntry: Identifiable, Codable, Sendable {
    public let id: Int
    public let ruler: Graha
    public let start: Date
    public let end: Date
    public let isDay: Bool
}

public struct SamkalpaInfo: Codable, Sendable {
    public let kaliElapsedYears: Int
    public let shakaYear: Int
    public let vikramaYear: Int
    public let samvatsaraName: String
    public let ayana: String
    public let rtu: String
    public let masa: String
    public let paksha: String
    public let ahargana: Double
}

public struct SolarEvents: Codable, Sendable {
    public let sunrise: Date
    public let sunset: Date
    public let solarNoon: Date
    public let dinamanaHours: Double
    public let ratrimanaHours: Double
    public let dinamanaGhati: GhatiTime
    public let ratrimanaGhati: GhatiTime
    public let sunDeclinationDeg: Double
    public let equationOfTimeMin: Double
    public let solarAltitudeNowDeg: Double
    public let solarAzimuthNowDeg: Double
    public let gnomonShadowRatio: Double?
}

public struct PanchangaSnapshot: Codable, Sendable {
    public let date: Date
    public let julianDay: Double
    public let location: GeoLocation
    public let engine: CalculationEngine
    public let ayanamsaMode: AyanamsaMode
    public let ayanamsaDegrees: Double
    public let bijaApplied: Bool
    public let samkalpa: SamkalpaInfo
    public let solar: SolarEvents
    public let currentIstakala: GhatiTime
    public let tithi: PanchangaLimb
    public let varaName: String
    public let varaSanskrit: String
    public let varaRuler: Graha
    public let nakshatra: PanchangaLimb
    public let yoga: PanchangaLimb
    public let karana: PanchangaLimb
    public let moonPhaseFraction: Double
    public let grahas: [GrahaPosition]
    public let lagnaLongitude: Double
    public let specialWindows: [TimeWindow]
    public let horas: [HoraEntry]
    public let vyatipataWarning: String?
}

public struct ComparisonSnapshot: Codable, Sendable {
    public let suryaSiddhanta: PanchangaSnapshot
    public let drgganita: PanchangaSnapshot
    public let ayanamsaDeltaArcMin: Double
    public let sunriseDeltaMinutes: Double
    public let tithiEndDeltaMinutes: Double?
    public let grahaDeltasDeg: [Graha: Double]
}

// MARK: - Eclipse Model

public enum EclipseKind: String, Codable, Sendable {
    case lunarTotal = "Total Lunar (Pūrṇa Candra Grahaṇa)"
    case lunarPartial = "Partial Lunar (Khaṇḍa Candra Grahaṇa)"
    case lunarPenumbral = "Penumbral Lunar (Māndya Candra Grahaṇa)"
    case solarTotal = "Total / Annular Solar (Khagrāsa Sūrya Grahaṇa)"
    case solarPartial = "Partial Solar (Khaṇḍa Sūrya Grahaṇa)"
}

public struct EclipseEvent: Identifiable, Codable, Sendable {
    public let id: String
    public let kind: EclipseKind
    public let isSolar: Bool
    public let engine: CalculationEngine
    public let sparsha: Date   // First contact
    public let madhya: Date    // Greatest eclipse
    public let moksha: Date    // Last contact
    public let magnitude: Double
    public let nodeSeparationDeg: Double
    public let durationMinutes: Double
    public let sunLongitude: Double
    public let moonLongitude: Double
    public let moonLatitudeDeg: Double
    public let summaryNote: String
}

// MARK: - Geographic Location

public struct GeoLocation: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let sanskritLabel: String?
    public let latitude: Double
    public let longitude: Double
    public let timeZoneIdentifier: String
    public let region: String

    public init(
        id: String,
        name: String,
        sanskritLabel: String? = nil,
        latitude: Double,
        longitude: Double,
        timeZoneIdentifier: String,
        region: String
    ) {
        self.id = id
        self.name = name
        self.sanskritLabel = sanskritLabel
        self.latitude = latitude
        self.longitude = longitude
        self.timeZoneIdentifier = timeZoneIdentifier
        self.region = region
    }

    public var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .gmt
    }

    public var utcOffsetHours: Double {
        Double(timeZone.secondsFromGMT()) / 3600.0
    }
}

// MARK: - Ghaṭī / Vighaṭī Time

public struct GhatiTime: Codable, Hashable, Sendable {
    public let ghati: Int
    public let vighati: Int
    public let vipala: Double
    public let isNegative: Bool

    public init(ghati: Int, vighati: Int, vipala: Double, isNegative: Bool = false) {
        self.ghati = ghati
        self.vighati = vighati
        self.vipala = vipala
        self.isNegative = isNegative
    }

    public var formatted: String {
        let s = isNegative ? "−" : ""
        return String(format: "%@%02d Gh %02d Vg %04.1f Vp", s, ghati, vighati, vipala)
    }

    public var compact: String {
        let s = isNegative ? "−" : ""
        return String(format: "%@%02d:%02d Gh", s, ghati, vighati)
    }

    public var totalGhatis: Double {
        let absVal = Double(ghati) + Double(vighati) / 60.0 + vipala / 3600.0
        return isNegative ? -absVal : absVal
    }
}

// MARK: - Classical Śloka Reference

public struct ShlokaReference: Identifiable, Sendable {
    public let id: String
    public let chapter: String
    public let verse: String
    public let topic: String
    public let devanagari: String
    public let transliteration: String
    public let meaning: String
}
