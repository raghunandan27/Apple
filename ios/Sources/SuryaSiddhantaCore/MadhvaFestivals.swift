import Foundation

/// Annual **Mādhva Festival, Ārādhanā, Tarpaṇa & Saṅkrānti** dynamic scanner.
public enum MadhvaFestivals {

    public struct FestivalEvent: Identifiable, Codable, Sendable {
        public let id: String
        public let date: Date
        public let nameEn: String
        public let nameKn: String
        public let category: String
    }

    private struct Rule {
        let id: String
        let en: String
        let kn: String
        let cat: String
        let masa: Int   // 0=Caitra..11=Phālguna (Amānta)
        let tithi: Int  // 1..30
    }

    private static let rules: [Rule] = [
        .init(id: "yugadi", en: "Yugādi", kn: "ಯುಗಾದಿ", cat: "Festival", masa: 0, tithi: 1),
        .init(id: "ramanavami", en: "Śrī Rāma Navamī", kn: "ಶ್ರೀ ರಾಮ ನವಮಿ", cat: "Jayantī", masa: 0, tithi: 9),
        .init(id: "akshaya", en: "Akṣaya Tṛtīyā", kn: "ಅಕ್ಷಯ ತೃತೀಯಾ", cat: "Festival", masa: 1, tithi: 3),
        .init(id: "narasimha", en: "Śrī Narasiṃha Jayantī", kn: "ಶ್ರೀ ನರಸಿಂಹ ಜಯಂತಿ", cat: "Jayantī", masa: 1, tithi: 14),
        .init(id: "shayana", en: "Śayanī Ekādaśī", kn: "ಶಯನೀ ಏಕಾದಶೀ", cat: "Ekādaśī", masa: 3, tithi: 11),
        .init(id: "raghavendra", en: "Śrī Rāghavendra Svāmi Ārādhanā", kn: "ಶ್ರೀ ರಾಘವೇಂದ್ರ ಸ್ವಾಮಿಗಳ ಮಧ್ಯಾರಾಧನೆ", cat: "Ārādhanā", masa: 4, tithi: 17),
        .init(id: "krishnashtami", en: "Śrī Kṛṣṇa Janmāṣṭamī (Udupi)", kn: "ಶ್ರೀ ಕೃಷ್ಣ ಜನ್ಮಾಷ್ಟಮಿ", cat: "Jayantī", masa: 4, tithi: 23),
        .init(id: "ganesha", en: "Śrī Gaṇeśa Caturthī", kn: "ಶ್ರೀ ಗಣೇಶ ಚತುರ್ಥಿ", cat: "Festival", masa: 5, tithi: 4),
        .init(id: "mahalaya", en: "Mahālaya Amāvāsyā (Tarpaṇa)", kn: "ಮಹಾಲಯ ಅಮಾವಾಸ್ಯೆ", cat: "Tarpaṇa", masa: 5, tithi: 30),
        .init(id: "madhvajayanti", en: "Vijayadaśamī / Madhvācārya Jayantī", kn: "ವಿಜಯದಶಮಿ / ಮಧ್ವ ಜಯಂತಿ", cat: "Jayantī", masa: 6, tithi: 10),
        .init(id: "dipavali", en: "Naraka Caturdaśī (Dīpāvalī)", kn: "ನರಕ ಚತುರ್ದಶಿ (ದೀಪಾವಳಿ)", cat: "Festival", masa: 6, tithi: 29),
        .init(id: "utthana", en: "Utthāna Ekādaśī", kn: "ಉತ್ಥಾನ ಏಕಾದಶೀ", cat: "Ekādaśī", masa: 7, tithi: 11),
        .init(id: "vaikuntha", en: "Vaikuṇṭha Ekādaśī", kn: "ವೈಕುಂಠ ಏಕಾದಶೀ", cat: "Ekādaśī", masa: 8, tithi: 11),
        .init(id: "purandara", en: "Śrī Purandara Dāsa Ārādhanā", kn: "ಶ್ರೀ ಪುರಂದರ ದಾಸರ ಆರಾಧನೆ", cat: "Ārādhanā", masa: 9, tithi: 30),
        .init(id: "madhvanavami", en: "Śrī Madhva Navamī", kn: "ಶ್ರೀ ಮಧ್ವ ನವಮಿ", cat: "Ārādhanā", masa: 10, tithi: 9),
        .init(id: "shivaratri", en: "Mahāśivarātri", kn: "ಮಹಾಶಿವರಾತ್ರಿ", cat: "Vrata", masa: 10, tithi: 29)
    ]

    public static func upcoming(
        from startDate: Date,
        days: Int = 365,
        location: GeoLocation,
        engine: CalculationEngine = .suryaSiddhanta,
        applyBija: Bool = false
    ) -> [FestivalEvent] {
        let eff: CalculationEngine = engine == .compare ? .suryaSiddhanta : engine
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = location.timeZone
        let base = cal.startOfDay(for: startDate).addingTimeInterval(7 * 3600)
        var events: [FestivalEvent] = []
        var seen = Set<String>()
        var prevSunRashi = -1

        for i in 0..<days {
            let d = base.addingTimeInterval(Double(i) * 86_400)
            let jd = SuryaSiddhantaEngine.julianDay(from: d)
            let sun = eff == .drgganita
                ? DrgganitaEngine.truePosition(for: .sun, julianDay: jd)
                : SuryaSiddhantaEngine.truePosition(for: .sun, julianDay: jd, applyBija: applyBija)
            let moon = eff == .drgganita
                ? DrgganitaEngine.truePosition(for: .moon, julianDay: jd)
                : SuryaSiddhantaEngine.truePosition(for: .moon, julianDay: jd, applyBija: applyBija)
            let tithi = Int(AngleMath.normalize360(moon.nirayanaLongitude - sun.nirayanaLongitude) / 12.0) % 30 + 1
            let masa = MadhvaPanchanga.amantaMasaIndex(at: d, engine: eff, applyBija: applyBija)

            if prevSunRashi == 8 && sun.rashi.rawValue == 9 {
                let key = "makara-\(i / 200)"
                if seen.insert(key).inserted {
                    events.append(.init(id: key, date: d, nameEn: "Makara Saṅkrānti", nameKn: "ಮಕರ ಸಂಕ್ರಾಂತಿ", category: "Saṅkrānti"))
                }
            }
            prevSunRashi = sun.rashi.rawValue

            for r in rules where r.masa == masa && r.tithi == tithi {
                let key = "\(r.id)-\(i / 250)"
                if seen.insert(key).inserted {
                    events.append(.init(id: r.id, date: d, nameEn: r.en, nameKn: r.kn, category: r.cat))
                }
            }
        }
        return events.sorted { $0.date < $1.date }
    }
}
