import Foundation

/// Authentic **Tārā Bala**, **Candra Bala**, and **Muhūrta** (Ṣoḍaśa Saṃskāra & everyday)
/// evaluation engine using classical *Muhūrta Cintāmaṇi* / *Dharmasindhu* rules.
public enum MuhurthaEngine {

    // MARK: - Tārā Bala (ತಾರಾ ಬಲ)

    public enum TaraQuality: String, Codable, Sendable {
        case excellent
        case good
        case neutral
        case avoid
    }

    public struct TaraBalaResult: Codable, Sendable {
        public let taraNumber: Int // 1..9
        public let countFromJanma: Int // 1..27
        public let nameEn: String
        public let nameKn: String
        public let meaningEn: String
        public let meaningKn: String
        public let quality: TaraQuality
        public let isFavorable: Bool
    }

    public static func taraBala(janmaNakIndex: Int, dayNakIndex: Int) -> TaraBalaResult {
        let j = ((janmaNakIndex % 27) + 27) % 27
        let d = ((dayNakIndex % 27) + 27) % 27
        let count = ((d - j + 27) % 27) + 1
        let taraNum = ((count - 1) % 9) + 1

        switch taraNum {
        case 1:
            return .init(taraNumber: 1, countFromJanma: count, nameEn: "Janma", nameKn: "ಜನ್ಮ",
                         meaningEn: "Mixed — caution for major journeys or surgery", meaningKn: "ಮಧ್ಯಮ — ಪ್ರಯಾಣ/ಹೊಸ ಕಾರ್ಯಗಳಿಗೆ ಎಚ್ಚರಿಕೆ",
                         quality: .neutral, isFavorable: false)
        case 2:
            return .init(taraNumber: 2, countFromJanma: count, nameEn: "Sampat", nameKn: "ಸಂಪತ್",
                         meaningEn: "Auspicious — prosperity, wealth & success", meaningKn: "ಶುಭ — ಸಂಪತ್ತು ಮತ್ತು ಅಭಿವೃದ್ಧಿ",
                         quality: .good, isFavorable: true)
        case 3:
            return .init(taraNumber: 3, countFromJanma: count, nameEn: "Vipat", nameKn: "ವಿಪತ್",
                         meaningEn: "Inauspicious — obstacles, avoid new beginnings", meaningKn: "ಅಶುಭ — ವಿಘ್ನಗಳು, ಹೊಸ ಕಾರ್ಯ ಬೇಡ",
                         quality: .avoid, isFavorable: false)
        case 4:
            return .init(taraNumber: 4, countFromJanma: count, nameEn: "Kṣema", nameKn: "ಕ್ಷೇಮ",
                         meaningEn: "Auspicious — well-being, harmony & safety", meaningKn: "ಶುಭ — ಕ್ಷೇಮ ಮತ್ತು ನೆಮ್ಮದಿ",
                         quality: .good, isFavorable: true)
        case 5:
            return .init(taraNumber: 5, countFromJanma: count, nameEn: "Pratyak", nameKn: "ಪ್ರತ್ಯಕ್",
                         meaningEn: "Inauspicious — delays & opposition", meaningKn: "ಅಶುಭ — ತಡೆಗಳು ಮತ್ತು ವಿರೋಧ",
                         quality: .avoid, isFavorable: false)
        case 6:
            return .init(taraNumber: 6, countFromJanma: count, nameEn: "Sādhana", nameKn: "ಸಾಧನ",
                         meaningEn: "Highly Auspicious — mastery & accomplishment", meaningKn: "ಅತಿ ಶುಭ — ಕಾರ್ಯಸಿದ್ಧಿ ಮತ್ತು ಯಶಸ್ಸು",
                         quality: .excellent, isFavorable: true)
        case 7:
            return .init(taraNumber: 7, countFromJanma: count, nameEn: "Naidhana (Vadha)", nameKn: "ನೈಧನ (ವಧ)",
                         meaningEn: "Strongly Inauspicious — avoid major saṃskāras", meaningKn: "ಅತ್ಯಂತ ಅಶುಭ — ಶುಭ ಕಾರ್ಯಗಳಿಗೆ ವರ್ಜ್ಯ",
                         quality: .avoid, isFavorable: false)
        case 8:
            return .init(taraNumber: 8, countFromJanma: count, nameEn: "Mitra", nameKn: "ಮಿತ್ರ",
                         meaningEn: "Auspicious — friendship, alliance & support", meaningKn: "ಶುಭ — ಸ್ನೇಹ ಮತ್ತು ಸಹಕಾರ",
                         quality: .good, isFavorable: true)
        default:
            return .init(taraNumber: 9, countFromJanma: count, nameEn: "Parama Mitra", nameKn: "ಪರಮ ಮಿತ್ರ",
                         meaningEn: "Highly Auspicious — supreme grace & fulfillment", meaningKn: "ಅತಿ ಶುಭ — ಶ್ರೇಷ್ಠ ಅನುಗ್ರಹ ಮತ್ತು ಶುಭಫಲ",
                         quality: .excellent, isFavorable: true)
        }
    }

    // MARK: - Candra Bala (ಚಂದ್ರ ಬಲ)

    public struct CandraBalaResult: Codable, Sendable {
        public let houseFromJanma: Int // 1..12
        public let isFavorable: Bool
        public let labelEn: String
        public let labelKn: String
    }

    public static func candraBala(janmaRashiIndex: Int, moonRashiIndex: Int) -> CandraBalaResult {
        let house = ((moonRashiIndex - janmaRashiIndex + 12) % 12) + 1
        if [1, 3, 6, 7, 10, 11].contains(house) {
            return .init(houseFromJanma: house, isFavorable: true,
                         labelEn: "Strong (\(house)th from Janma Rāśi)",
                         labelKn: "ಬಲವಾಗಿದೆ (ಜನ್ಮ ರಾಶಿಯಿಂದ \(house)ನೇ)")
        } else if [4, 8, 12].contains(house) {
            let tag = house == 8 ? "Aṣṭama Candra" : "Weak"
            let tagKn = house == 8 ? "ಅಷ್ಟಮ ಚಂದ್ರ" : "ದುರ್ಬಲ"
            return .init(houseFromJanma: house, isFavorable: false,
                         labelEn: "Avoid — \(tag) (\(house)th)",
                         labelKn: "ವರ್ಜ್ಯ — \(tagKn) (\(house)ನೇ)")
        } else {
            return .init(houseFromJanma: house, isFavorable: true,
                         labelEn: "Moderate (\(house)th from Janma Rāśi)",
                         labelKn: "ಮಧ್ಯಮ (ಜನ್ಮ ರಾಶಿಯಿಂದ \(house)ನೇ)")
        }
    }

    // MARK: - Muhūrta Scenarios (Ṣoḍaśa Saṃskāras & Daily Life)

    public struct MuhurthaScenario: Identifiable, Sendable {
        public let id: String
        public let nameEn: String
        public let nameKn: String
        public let devanagari: String
        public let category: String
        /// 1-based Tithi numbers within a fortnight (1..15, where 15=Pūrṇimā)
        public let goodTithis: Set<Int>
        /// 0=Sun..6=Sat
        public let goodVaras: Set<Int>
        /// 0-based Nakṣatra indices (0=Aśvinī..26=Revatī)
        public let goodNakshatras: Set<Int>
        public let preferShukla: Bool
        public let preferUttarayana: Bool
        public let summaryEn: String
        public let summaryKn: String
    }

    /// 12 classical life & ritual Muhūrta scenarios.
    public static let scenarios: [MuhurthaScenario] = [
        .init(id: "garbhadhana", nameEn: "Garbhādhāna", nameKn: "ಗರ್ಭಾಧಾನ", devanagari: "गर्भाधानम्",
              category: "Saṃskāra",
              goodTithis: [1, 2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [3, 4, 7, 11, 12, 14, 16, 20, 21, 22, 23, 25, 26],
              preferShukla: false, preferUttarayana: false,
              summaryEn: "Conception rite. Both Śukla & early Kṛṣṇa (1–10) accepted. Avoid Rikta (4, 9, 14), Amāvāsyā & eclipses.",
              summaryKn: "ಸಂತಾನ ಪ್ರಾರ್ಥನೆ. ಶುಕ್ಲ ಮತ್ತು ಕೃಷ್ಣ (1–10) ಎರಡೂ ಸ್ವೀಕಾರಾರ್ಹ. ರಿಕ್ತ ತಿಥಿ (4, 9, 14), ಅಮಾವಾಸ್ಯೆ ಮತ್ತು ಗ್ರಹಣ ವರ್ಜ್ಯ."),
        .init(id: "pumsavana", nameEn: "Puṃsavana", nameKn: "ಪುಂಸವನ", devanagari: "पुंसवनम्",
              category: "Saṃskāra",
              goodTithis: [1, 2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [0, 2, 4], // Sun, Tue, Thu (male-attributed classical days)
              goodNakshatras: [0, 3, 4, 6, 7, 12, 16, 21, 25, 26],
              preferShukla: true, preferUttarayana: false,
              summaryEn: "3rd month prenatal protection rite. Best in Puṣya, Rohiṇī, Hasta, Śravaṇa or Punarvasu.",
              summaryKn: "ಗರ್ಭದ 3ನೇ ತಿಂಗಳ ಸಂಸ್ಕಾರ. ಪುಷ್ಯ, ರೋಹಿಣಿ, ಹಸ್ತ, ಶ್ರವಣ ಅಥವಾ ಪುನರ್ವಸು ನಕ್ಷತ್ರಗಳು ಶ್ರೇಷ್ಠ."),
        .init(id: "simantonnayana", nameEn: "Sīmantonnayana", nameKn: "ಸೀಮಂತೋನ್ನಯನ", devanagari: "सीमन्तोन्नयनम्",
              category: "Saṃskāra",
              goodTithis: [2, 3, 5, 7, 10, 11, 13],
              goodVaras: [0, 1, 3, 4, 5],
              goodNakshatras: [3, 4, 6, 7, 11, 12, 20, 21, 25, 26],
              preferShukla: true, preferUttarayana: false,
              summaryEn: "4th, 6th or 8th month prenatal blessing rite in bright fortnight (Śukla Pakṣa).",
              summaryKn: "ಗರ್ಭದ 4, 6 ಅಥವಾ 8ನೇ ತಿಂಗಳಲ್ಲಿ ಶುಕ್ಲ ಪಕ್ಷದಲ್ಲಿ ಆಚರಿಸುವ ಮಂಗಳ ಸಂಸ್ಕಾರ."),
        .init(id: "namakarana", nameEn: "Nāmakaraṇa", nameKn: "ನಾಮಕರಣ", devanagari: "नामकरणम्",
              category: "Saṃskāra",
              goodTithis: [1, 2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [0, 3, 4, 6, 7, 11, 12, 14, 16, 20, 21, 22, 23, 25, 26],
              preferShukla: false, preferUttarayana: false,
              summaryEn: "Naming ceremony (both pakṣas valid — 11th/12th day or auspicious fixed/movable nakṣatra).",
              summaryKn: "ಶಿಶುವಿನ ನಾಮಕರಣ — ಶುಕ್ಲ/ಕೃಷ್ಣ ಎರಡೂ ಪಕ್ಷಗಳಲ್ಲಿ ಶ್ರೇಷ್ಠ."),
        .init(id: "annaprashana", nameEn: "Annaprāśana", nameKn: "ಅನ್ನಪ್ರಾಶನ", devanagari: "अन्नप्राशनम्",
              category: "Saṃskāra",
              goodTithis: [2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [0, 3, 4, 6, 7, 11, 12, 13, 14, 16, 20, 21, 22, 23, 25, 26],
              preferShukla: false, preferUttarayana: false,
              summaryEn: "First solid food (6th/8th month boys, 5th/7th/9th girls). Both Śukla & Kṛṣṇa (1–10) valid.",
              summaryKn: "ಮೊದಲ ಅನ್ನಪ್ರಾಶನ — ಶುಕ್ಲ ಮತ್ತು ಕೃಷ್ಣ (1–10) ಎರಡೂ ಪಕ್ಷ ಶುಭ."),
        .init(id: "chaula", nameEn: "Caula (Muṇḍana)", nameKn: "ಚೌಲ (ಮುಂಡನ)", devanagari: "चौलं / मुण्डनम्",
              category: "Saṃskāra",
              goodTithis: [2, 3, 5, 7, 10, 11, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [0, 4, 6, 7, 12, 13, 14, 21, 22, 23, 26],
              preferShukla: false, preferUttarayana: true,
              summaryEn: "First tonsure ceremony; both pakṣas (Kṛṣṇa 1–10) valid, Uttarāyaṇa preferred.",
              summaryKn: "ಮೊದಲ ಚೌಲಕರ್ಮ — ಎರಡೂ ಪಕ್ಷಗಳು (ಕೃಷ್ಣ 1–10) ಸರಿ; ಉತ್ತರಾಯಣ ಶ್ರೇಷ್ಠ."),
        .init(id: "aksharabhyasa", nameEn: "Akṣarābhyāsa", nameKn: "ಅಕ್ಷರಾಭ್ಯಾಸ", devanagari: "अक्षराभ्यासः",
              category: "Education",
              goodTithis: [2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [0, 3, 4, 6, 7, 12, 13, 14, 16, 21, 22, 26],
              preferShukla: false, preferUttarayana: true,
              summaryEn: "Initiation into learning. Both pakṣas valid; Uttarāyaṇa preferred.",
              summaryKn: "ವಿದ್ಯಾರಂಭ — ಎರಡೂ ಪಕ್ಷಗಳು ಶುಭ; ಉತ್ತರಾಯಣ ಶ್ರೇಷ್ಠ."),
        .init(id: "upanayana", nameEn: "Upanayana", nameKn: "ಉಪನಯನ (ಮುಂಜಿ)", devanagari: "उपनयनम्",
              category: "Saṃskāra",
              goodTithis: [2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [0, 1, 3, 4, 5],
              goodNakshatras: [0, 3, 4, 6, 7, 11, 12, 13, 14, 16, 20, 21, 22, 23, 25, 26],
              preferShukla: true, preferUttarayana: true,
              summaryEn: "Sacred thread ceremony. Strongly observed in Uttarāyaṇa (Māgha–Jyeṣṭha) & Śukla Pakṣa.",
              summaryKn: "ಬ್ರಹ್ಮೋಪದೇಶ / ಮುಂಜಿ — ಉತ್ತರಾಯಣ ಹಾಗೂ ಶುಕ್ಲ ಪಕ್ಷ ಅತಿ ಶ್ರೇಷ್ಠ."),
        .init(id: "vivaha", nameEn: "Vivāha (Marriage)", nameKn: "ವಿವಾಹ (ಮದುವೆ)", devanagari: "विवाहः",
              category: "Major Life",
              goodTithis: [2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [3, 4, 9, 11, 12, 14, 16, 18, 20, 25, 26],
              preferShukla: true, preferUttarayana: true,
              summaryEn: "Wedding ceremony. Check Kuja/Aṣṭakūṭa matching, Guru–Śukra combustion & Tārā Bala.",
              summaryKn: "ಶುಭ ವಿವಾಹ — ಗುರು–ಶುಕ್ರ ಮೌಢ್ಯವಿಲ್ಲದೆ, ತಾರಾಬಲ ಮತ್ತು ಚಂದ್ರಬಲ ಸಹಿತವಾಗಿ ಆಚರಿಸಿ."),
        .init(id: "grihapravesha", nameEn: "Gṛha Praveśa", nameKn: "ಗೃಹಪ್ರವೇಶ", devanagari: "गृहप्रवेशः",
              category: "Vāstu",
              goodTithis: [2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [3, 4, 11, 13, 16, 20, 22, 25, 26],
              preferShukla: false, preferUttarayana: true,
              summaryEn: "Housewarming in fixed/gentle nakṣatras. Both Śukla & Kṛṣṇa (1–10) valid; Uttarāyaṇa preferred.",
              summaryKn: "ಗೃಹಪ್ರವೇಶ / ವಾಸ್ತು — ಸ್ಥಿರ/ಮೃದು ನಕ್ಷತ್ರ, ಎರಡೂ ಪಕ್ಷಗಳು (ಕೃಷ್ಣ 1–10) ಸರಿ; ಉತ್ತರಾಯಣ ಶ್ರೇಷ್ಠ."),
        .init(id: "yatra", nameEn: "Yātrā (Journey)", nameKn: "ಯಾತ್ರೆ (ಪ್ರಯಾಣ)", devanagari: "यात्रा",
              category: "Daily",
              goodTithis: [2, 3, 5, 7, 10, 11, 13],
              goodVaras: [0, 1, 3, 4, 5],
              goodNakshatras: [0, 4, 6, 7, 12, 14, 16, 21, 22, 26],
              preferShukla: false, preferUttarayana: false,
              summaryEn: "Starting a journey. Avoid Diśāśūla, Rikta tithis & Vipat/Naidhana Tārā.",
              summaryKn: "ಪ್ರಯಾಣ — ದಿಶಾಶೂಲ, ರಿಕ್ತ ತಿಥಿ ಹಾಗೂ ವಿಪತ್/ನೈಧನ ತಾರೆಯನ್ನು ವರ್ಜಿಸಿ."),
        .init(id: "vyapara", nameEn: "Business / Vehicle", nameKn: "ವ್ಯಾಪಾರ / ವಾಹನ", devanagari: "व्यापार / वाहनम्",
              category: "Daily",
              goodTithis: [2, 3, 5, 7, 10, 11, 12, 13],
              goodVaras: [1, 3, 4, 5],
              goodNakshatras: [0, 3, 4, 6, 7, 11, 12, 13, 14, 16, 20, 21, 22, 25, 26],
              preferShukla: false, preferUttarayana: false,
              summaryEn: "New venture, shop opening or vehicle purchase — both pakṣas valid. Abhijit Muhūrta adds strength.",
              summaryKn: "ಹೊಸ ವ್ಯಾಪಾರ, ವಾಹನ ಖರೀದಿ — ಎರಡೂ ಪಕ್ಷಗಳು ಶುಭ (ಅಭಿಜಿತ್ ಮುಹೂರ್ತ ಅತಿ ಉತ್ತಮ).")
    ]

    public struct DayEvaluation: Identifiable, Sendable {
        public var id: Double { date.timeIntervalSince1970 }
        public let date: Date
        public let score: Int // 0..100
        public let tithiOK: Bool
        public let varaOK: Bool
        public let nakshatraOK: Bool
        public let taraOK: Bool
        public let tithiName: String
        public let nakshatraName: String
        public let tara: TaraBalaResult
    }

    public static func evaluate(
        scenario: MuhurthaScenario,
        snapshot: PanchangaSnapshot,
        janmaNakIndex: Int
    ) -> DayEvaluation {
        let t30 = snapshot.tithi.index
        let tNum15 = ((t30 - 1) % 15) + 1
        let isRikta = [4, 9, 14].contains(tNum15)
        let isWeakTail = t30 >= 27 || t30 == 30 // Avoid Kṛṣṇa 12–14 & Amāvāsyā
        let tOK = scenario.goodTithis.contains(tNum15) && !isRikta && !isWeakTail

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = snapshot.location.timeZone
        let wd = cal.component(.weekday, from: snapshot.date) - 1 // 0=Sun..6=Sat
        let vOK = scenario.goodVaras.contains(wd)

        let moonPos = snapshot.grahas.first(where: { $0.graha == .moon })!
        let dayNak = moonPos.nakshatraIndex
        let nOK = scenario.goodNakshatras.contains(dayNak)

        let tb = taraBala(janmaNakIndex: janmaNakIndex, dayNakIndex: dayNak)

        var score = 0
        if tOK { score += 25 }
        if vOK { score += 20 }
        if nOK { score += 25 }
        if tb.isFavorable { score += 20 }
        if !scenario.preferShukla || snapshot.tithi.index <= 15 { score += 5 }
        if !scenario.preferUttarayana || snapshot.samkalpa.ayana.contains("Uttarāyaṇa") { score += 5 }

        return DayEvaluation(
            date: snapshot.date,
            score: min(100, score),
            tithiOK: tOK, varaOK: vOK, nakshatraOK: nOK, taraOK: tb.isFavorable,
            tithiName: snapshot.tithi.name,
            nakshatraName: snapshot.nakshatra.name,
            tara: tb
        )
    }

    public static func findBestDates(
        scenario: MuhurthaScenario,
        from startDate: Date,
        days: Int = 60,
        location: GeoLocation,
        engine: CalculationEngine,
        janmaNakIndex: Int,
        applyBija: Bool = false
    ) -> [DayEvaluation] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = location.timeZone
        let base = cal.startOfDay(for: startDate).addingTimeInterval(9.0 * 3600.0) // morning Muhūrta check
        var hits: [DayEvaluation] = []
        for i in 0..<days {
            let d = base.addingTimeInterval(Double(i) * 86_400.0)
            let snap = PanchangaCalculator.snapshot(date: d, location: location, engine: engine, applyBija: applyBija)
            let ev = evaluate(scenario: scenario, snapshot: snap, janmaNakIndex: janmaNakIndex)
            if ev.score >= 70 {
                hits.append(ev)
            }
        }
        return hits.sorted { $0.date < $1.date }
    }
}
