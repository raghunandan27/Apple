import Foundation

/// Verbatim classical parameters from the *Sūrya Siddhānta* (Burgess 1860 edition)
/// Chapter I (Madhyamādhikāra), Chapter II (Spaṣṭādhikāra), Chapter III (Tripraśnādhikāra),
/// and Chapters IV–V (Grahaṇādhikāra).
public enum SuryaSiddhantaConstants {

    // MARK: - Cosmic Epochs & Time Counts (Ch. I, v.15–34)

    /// Solar years in one Kalpa (Day of Brahmā)
    public static let kalpaSolarYears: Double = 4_320_000_000.0

    /// Solar years in one Mahāyuga (Caturyuga)
    public static let mahayugaSolarYears: Double = 4_320_000.0

    /// Civil days (Sāvana days) in one Mahāyuga — exact classical integer
    public static let mahayugaCivilDays: Double = 1_577_917_828.0

    /// Lunar days (Tithis) in one Mahāyuga
    public static let mahayugaTithis: Double = 1_603_000_080.0

    /// Intercalary months (Adhimāsas) in one Mahāyuga
    public static let mahayugaAdhimasas: Double = 1_593_336.0

    /// Subtractive lunar days (Tithikṣayas / Avama) in one Mahāyuga
    public static let mahayugaTithiKshayas: Double = 25_082_252.0

    /// Solar years elapsed from active creation (Sṛṣṭi) to start of Kali Yuga (Ch. I, v.23–24)
    /// (1,972,944,000 − 17,064,000 = 1,955,880,000)
    public static let srishtiToKaliYears: Double = 1_955_880_000.0

    /// Fraction of a Kalpa elapsed at Kali Yuga epoch = 0.45275 exact
    public static let kaliKalpaFraction: Double = srishtiToKaliYears / kalpaSolarYears

    /// Julian Day (UT) of Kali Yuga commencement at Ujjain local midnight (Ardharātrika):
    /// Feb 17/18, 3102 BCE (JD 588465.5 LMT Ujjain − 75.7682°/360° = 588465.289533 UT).
    public static let kaliEpochJD_MidnightUjjainUT: Double = 588_465.5 - (ujjainLongitudeDeg / 360.0)

    /// Julian Day (UT) of Kali Yuga sunrise epoch (mean sunrise Feb 18, 3102 BCE Ujjain — Audāyika)
    public static let kaliEpochJD_SunriseUjjain: Double = 588_465.75 - (ujjainLongitudeDeg / 360.0)

    /// Classical prime meridian (Laṅkā / Ujjain) east longitude in degrees
    public static let ujjainLongitudeDeg: Double = 75.7682

    /// Classical latitude of Ujjain (Avanti)
    public static let ujjainLatitudeDeg: Double = 23.1765

    /// Standard obliquity of the ecliptic (Paramakrānti) in Sūrya Siddhānta (Ch. II, v.28)
    public static let obliquityDeg: Double = 24.0

    /// Classical sine table radius (Trijyā) in arcminutes (Ch. II, v.15–22)
    public static let trijya: Double = 3438.0

    /// Mean tropical/sidereal solar year in Sūrya Siddhānta days
    public static let solarYearDays: Double = mahayugaCivilDays / mahayugaSolarYears // 365.258756481...

    /// Earth circumference in classical Yojanas (Ch. I, v.59)
    public static let earthCircumferenceYojana: Double = 5_059.0

    // MARK: - Revolutions per Mahāyuga (Ch. I, v.29–34)

    public static let mahayugaRevolutions: [Graha: Double] = [
        .sun: 4_320_000.0,
        .moon: 57_753_336.0,
        .mars: 2_296_832.0,
        .mercury: 4_320_000.0,     // Inner planet mean longitude tracks mean Sun
        .jupiter: 364_220.0,
        .venus: 4_320_000.0,       // Inner planet mean longitude tracks mean Sun
        .saturn: 146_568.0,
        .rahu: -232_238.0          // Retrograde revolutions of Moon's ascending node
    ]

    /// Śīghrocca revolutions per Mahāyuga (for inner planets, their heliocentric orbital count;
    /// for outer planets, the mean Sun).
    public static let sighroccaMahayugaRevolutions: [Graha: Double] = [
        .mars: 4_320_000.0,
        .mercury: 17_937_060.0,
        .jupiter: 4_320_000.0,
        .venus: 7_022_376.0,
        .saturn: 4_320_000.0
    ]

    // MARK: - Mandocca (Apogee / Aphelion) Revolutions per Kalpa (Ch. I, v.41)

    /// Forward (eastward) revolutions of the line of apsides per Kalpa (4.32B years)
    public static let mandoccaKalpaRevolutions: [Graha: Double] = [
        .sun: 387.0,
        .moon: 488_203_000.0, // 488,203 per Mahāyuga × 1000
        .mars: 204.0,
        .mercury: 368.0,
        .jupiter: 900.0,
        .venus: 535.0,
        .saturn: 39.0
    ]

    /// Exact Kali Yuga epoch mandocca longitudes derived from `mandoccaKalpaRevolutions × 0.45275`
    /// (Matches Burgess 1860 table: Sun 77°07′48″, Moon 90°00′, Mars 129°57′36″, Mercury 220°19′12″,
    /// Jupiter 171°00′, Venus 79°39′, Saturn 236°36′36″).
    public static let kaliEpochMandoccaDeg: [Graha: Double] = [
        .sun: 77.13,
        .moon: 90.0,
        .mars: 129.96,
        .mercury: 220.32,
        .jupiter: 171.0,
        .venus: 79.65,
        .saturn: 236.61
    ]

    // MARK: - Planetary Nodes (Pāta) Revolutions per Kalpa (Retrograde, Ch. I, v.42)

    public static let nodeKalpaRevolutionsRetrograde: [Graha: Double] = [
        .moon: 232_238_000.0,
        .mars: 214.0,
        .mercury: 488.0,
        .jupiter: 174.0,
        .venus: 903.0,
        .saturn: 662.0
    ]

    /// Maximum geocentric latitude (Parama-Vikṣepa) in degrees (Ch. I, v.68–70)
    public static let maxLatitudeDeg: [Graha: Double] = [
        .sun: 0.0,
        .moon: 4.5,    // 270′
        .mars: 1.5,    // 90′
        .mercury: 2.0, // 120′
        .jupiter: 1.0, // 60′
        .venus: 2.0,   // 120′
        .saturn: 2.0   // 120′
    ]

    // MARK: - Pulsating Epicycle Circumferences (Paridhi, Ch. II, v.34–38)

    public struct EpicyclePair: Sendable {
        public let evenDeg: Double // at 90° & 270° (yugmānte)
        public let oddDeg: Double  // at 0°/360° & 180° (oje)
    }

    public static let mandaEpicycles: [Graha: EpicyclePair] = [
        .sun: EpicyclePair(evenDeg: 14.0, oddDeg: 13.0 + 40.0 / 60.0),
        .moon: EpicyclePair(evenDeg: 32.0, oddDeg: 31.0 + 40.0 / 60.0),
        .mars: EpicyclePair(evenDeg: 75.0, oddDeg: 72.0),
        .mercury: EpicyclePair(evenDeg: 30.0, oddDeg: 28.0),
        .jupiter: EpicyclePair(evenDeg: 33.0, oddDeg: 32.0),
        .venus: EpicyclePair(evenDeg: 12.0, oddDeg: 11.0),
        .saturn: EpicyclePair(evenDeg: 49.0, oddDeg: 48.0)
    ]

    public static let sighraEpicycles: [Graha: EpicyclePair] = [
        .mars: EpicyclePair(evenDeg: 235.0, oddDeg: 232.0),
        .mercury: EpicyclePair(evenDeg: 133.0, oddDeg: 132.0),
        .jupiter: EpicyclePair(evenDeg: 70.0, oddDeg: 72.0),
        .venus: EpicyclePair(evenDeg: 262.0, oddDeg: 260.0),
        .saturn: EpicyclePair(evenDeg: 39.0, oddDeg: 40.0)
    ]

    // MARK: - Classical Bīja Saṃskāra (Revolutions/Mahāyuga adjustment, traditional Siddhāntic correction)

    /// Optional traditional Bīja corrections (Makaranda / Grahalāghava-inspired corrections)
    /// that reconcile secular drift in pure Sūrya Siddhānta over 5,000+ years of Kali Yuga.
    public static let bijaRevCorrectionPerMahayuga: [Graha: Double] = [
        .sun: 1.0,
        .moon: 0.0,
        .mars: 3.0,
        .mercury: 0.0,
        .jupiter: -12.0,
        .venus: 0.0,
        .saturn: 14.0,
        .rahu: -9.0
    ]

    public static let bijaSighraCorrectionPerMahayuga: [Graha: Double] = [
        .mercury: -15.0,
        .venus: -20.0
    ]

    // MARK: - Mean Angular Diameters (arcminutes)

    public static let meanDiameterArcMin: [Graha: Double] = [
        .sun: 32.5,
        .moon: 32.0,
        .mars: 0.12,
        .mercury: 0.15,
        .jupiter: 0.65,
        .venus: 0.42,
        .saturn: 0.30,
        .rahu: 0.0,
        .ketu: 0.0
    ]

    // MARK: - Classical 24 Ardha-Jyā (Sine) Table (Ch. II, v.17–22, R = 3438)

    public static let jyāTable24: [Double] = [
        0, 225, 449, 671, 890, 1105, 1315, 1520,
        1719, 1910, 2093, 2267, 2431, 2585, 2728, 2859,
        2978, 3084, 3177, 3256, 3321, 3372, 3409, 3431, 3438
    ]

    /// Traditional Sūrya Siddhānta piecewise-linear Ardha-Jyā interpolation (3°45′ intervals).
    public static func siddhantaSin(_ angleDeg: Double) -> Double {
        let a = AngleMath.normalize360(angleDeg)
        let sign: Double = a <= 180.0 ? 1.0 : -1.0
        var q = a <= 180.0 ? a : a - 180.0
        if q > 90.0 { q = 180.0 - q }
        let idxFloat = q / 3.75
        let idx = min(23, Int(idxFloat))
        let frac = idxFloat - Double(idx)
        let val = jyāTable24[idx] + frac * (jyāTable24[idx + 1] - jyāTable24[idx])
        return sign * (val / trijya)
    }

    // MARK: - Trepidation (Ayanacalana) Parameters (Ch. III, v.9–10)

    /// Complete oscillations in one Mahāyuga (period = 7,200 years)
    public static let ayanamsaOscillationsPerMahayuga: Double = 600.0
    /// Maximum swing in degrees east/west
    public static let ayanamsaMaxSwingDeg: Double = 27.0
    /// Year of zero Ayanāṃśa (Kali 3600 expired / Śaka 421 / 499 CE)
    public static let ayanamsaZeroYearCE: Double = 499.0
    /// Annual rate = 54 arcseconds / year
    public static let ayanamsaRateArcSecPerYear: Double = 54.0

    // MARK: - Cultural & Calendar Catalogs

    public struct NakshatraMeta: Sendable {
        public let name: String
        public let devanagari: String
        public let ruler: Graha
        public let deity: String
    }

    public static let nakshatras: [NakshatraMeta] = [
        .init(name: "Aśvinī", devanagari: "अश्विनी", ruler: .ketu, deity: "Aśvinī Kumāra"),
        .init(name: "Bharaṇī", devanagari: "भरणी", ruler: .venus, deity: "Yama"),
        .init(name: "Kṛttikā", devanagari: "कृत्तिका", ruler: .sun, deity: "Agni"),
        .init(name: "Rohiṇī", devanagari: "रोहिणी", ruler: .moon, deity: "Prajāpati"),
        .init(name: "Mṛgaśirā", devanagari: "मृगशिरा", ruler: .mars, deity: "Soma"),
        .init(name: "Ārdrā", devanagari: "आर्द्रा", ruler: .rahu, deity: "Rudra"),
        .init(name: "Punarvasu", devanagari: "पुनर्वसुः", ruler: .jupiter, deity: "Aditi"),
        .init(name: "Puṣya", devanagari: "पुष्यः", ruler: .saturn, deity: "Bṛhaspati"),
        .init(name: "Āśleṣā", devanagari: "आश्लेषा", ruler: .mercury, deity: "Sarpa"),
        .init(name: "Maghā", devanagari: "मघा", ruler: .ketu, deity: "Pitṛs"),
        .init(name: "Pūrva Phalgunī", devanagari: "पूर्वफाल्गुनी", ruler: .venus, deity: "Bhaga"),
        .init(name: "Uttara Phalgunī", devanagari: "उत्तरफाल्गुनी", ruler: .sun, deity: "Aryaman"),
        .init(name: "Hasta", devanagari: "हस्तः", ruler: .moon, deity: "Savitṛ"),
        .init(name: "Citrā", devanagari: "चित्रा", ruler: .mars, deity: "Tvaṣṭṛ"),
        .init(name: "Svātī", devanagari: "स्वाती", ruler: .rahu, deity: "Vāyu"),
        .init(name: "Viśākhā", devanagari: "विशाखा", ruler: .jupiter, deity: "Indrāgni"),
        .init(name: "Anurādhā", devanagari: "अनुराधा", ruler: .saturn, deity: "Mitra"),
        .init(name: "Jyeṣṭhā", devanagari: "ज्येष्ठा", ruler: .mercury, deity: "Indra"),
        .init(name: "Mūla", devanagari: "मूलम्", ruler: .ketu, deity: "Nirṛti"),
        .init(name: "Pūrva Āṣāḍhā", devanagari: "पूर्वाषाढा", ruler: .venus, deity: "Āpaḥ"),
        .init(name: "Uttara Āṣāḍhā", devanagari: "उत्तराषाढा", ruler: .sun, deity: "Viśvedevāḥ"),
        .init(name: "Śravaṇa", devanagari: "श्रवणः", ruler: .moon, deity: "Viṣṇu"),
        .init(name: "Dhaniṣṭhā", devanagari: "धनिष्ठा", ruler: .mars, deity: "Vasu"),
        .init(name: "Śatabhiṣā", devanagari: "शतभिषा", ruler: .rahu, deity: "Varuṇa"),
        .init(name: "Pūrva Bhādrapadā", devanagari: "पूर्वभाद्रपदा", ruler: .jupiter, deity: "Aja Ekapād"),
        .init(name: "Uttara Bhādrapadā", devanagari: "उत्तरभाद्रपदा", ruler: .saturn, deity: "Ahirbudhnya"),
        .init(name: "Revatī", devanagari: "रेवती", ruler: .mercury, deity: "Pūṣan")
    ]

    public static let tithiNames: [(String, String)] = [
        ("Pratipadā", "प्रतिपदा"), ("Dvitīyā", "द्वितीया"), ("Tṛtīyā", "तृतीया"),
        ("Caturthī", "चतुर्थी"), ("Pañcamī", "पञ्चमी"), ("Ṣaṣṭhī", "षष्ठी"),
        ("Saptamī", "सप्तमी"), ("Aṣṭamī", "अष्टमी"), ("Navamī", "नवमी"),
        ("Daśamī", "दशमी"), ("Ekādaśī", "एकादशी"), ("Dvādaśī", "द्वादशी"),
        ("Trayodaśī", "त्रयोदशी"), ("Caturdaśī", "चतुर्दशी"), ("Pūrṇimā", "पूर्णिमा"),
        ("Amāvāsyā", "अमावास्या")
    ]

    public static let yogaNames: [(String, String)] = [
        ("Viṣkambha", "विष्कम्भः"), ("Prīti", "प्रीतिः"), ("Āyuṣmān", "आयुष्मान्"),
        ("Saubhāgya", "सौभाग्यम्"), ("Śobhana", "शोभनम्"), ("Atigaṇḍa", "अतिगण्डः"),
        ("Sukarmā", "सुकर्मा"), ("Dhṛti", "धृतिः"), ("Śūla", "शूलः"),
        ("Gaṇḍa", "गण्डः"), ("Vṛddhi", "वृद्धिः"), ("Dhruva", "ध्रुवः"),
        ("Vyāghāta", "व्याघातः"), ("Harṣaṇa", "हर्षणम्"), ("Vajra", "वज्रम्"),
        ("Siddhi", "सिद्धिः"), ("Vyatīpāta", "व्यतीपातः"), ("Varīyān", "वरीयान्"),
        ("Parigha", "परिघः"), ("Śiva", "शिवः"), ("Siddha", "सिद्धः"),
        ("Sādhya", "साध्यः"), ("Śubha", "शुभः"), ("Śukla", "शुक्लः"),
        ("Brahma", "ब्रह्म"), ("Indra", "इन्द्रः"), ("Vaidhṛti", "वैधृतिः")
    ]

    public static let movableKaranas: [(String, String)] = [
        ("Bava", "बवः"), ("Bālava", "बालवः"), ("Kaulava", "कौलवः"),
        ("Taitila", "तैतिलः"), ("Garaja", "गरजः"), ("Vaṇija", "वणिजः"),
        ("Viṣṭi (Bhadrā)", "विष्टिः")
    ]

    public static let fixedKaranas: [(String, String)] = [
        ("Śakuni", "शकुनिः"), ("Catuṣpāda", "चतुष्पादः"),
        ("Nāga", "नागः"), ("Kiṃstughna", "किंस्तुघ्नः")
    ]

    public static let varas: [(name: String, sanskrit: String, ruler: Graha)] = [
        ("Ravivāra", "रविवारः", .sun),
        ("Somavāra", "सोमवारः", .moon),
        ("Maṅgalavāra", "मङ्गलवारः", .mars),
        ("Budhavāra", "बुधवारः", .mercury),
        ("Guruvāra", "गुरुवारः", .jupiter),
        ("Śukravāra", "शुक्रवारः", .venus),
        ("Śanivāra", "शनिवारः", .saturn)
    ]

    public static let masas: [String] = [
        "Caitra", "Vaiśākha", "Jyeṣṭha", "Āṣāḍha", "Śrāvaṇa", "Bhādrapada",
        "Āśvina", "Kārtika", "Mārgaśīrṣa", "Pauṣa", "Māgha", "Phālguna"
    ]

    public static let rtus: [String] = [
        "Vasanta (Spring)", "Grīṣma (Summer)", "Varṣā (Monsoon)",
        "Śarad (Autumn)", "Hemanta (Pre-Winter)", "Śiśira (Winter)"
    ]

    public static let samvatsaras: [String] = [
        "Prabhava", "Vibhava", "Śukla", "Pramoda", "Prajāpati", "Aṅgirasa",
        "Śrīmukha", "Bhāva", "Yuva", "Dhātṛ", "Īśvara", "Bahudhānya",
        "Pramāthin", "Vikrama", "Vṛṣa", "Citrabhānu", "Svabhānu", "Tāraṇa",
        "Pārthiva", "Vyaya", "Sarvajit", "Sarvadhārin", "Virodhin", "Vikṛta",
        "Khara", "Nandana", "Vijaya", "Jaya", "Manmatha", "Durmukha",
        "Hemalamba", "Vilamba", "Vikārin", "Śārvarin", "Plava", "Śubhakṛt",
        "Śobhakṛt", "Krodhin", "Viśvāvasu", "Parābhava", "Plavaṅga", "Kīlaka",
        "Saumya", "Sādhāraṇa", "Virodhikṛt", "Paridhāvin", "Pramādin", "Ānanda",
        "Rākṣasa", "Nala", "Piṅgala", "Kālayukti", "Siddhārtha", "Raudra",
        "Durmati", "Dundubhi", "Rudhirodgārin", "Raktākṣa", "Krodhana", "Akṣaya"
    ]

    // MARK: - Classical Śloka Reference Library

    public static let shlokas: [ShlokaReference] = [
        .init(
            id: "ss-1-10",
            chapter: "Ch. I (Madhyamādhikāra)",
            verse: "10–11",
            topic: "Measurement of Time & Prāṇa",
            devanagari: "लोकानामन्तकृत्कालः कालोऽन्यः कलनात्मकः । स द्विधा स्थूलसूक्ष्मत्वान्मूर्तश्चामूर्त उच्यते ॥\nप्राणादिः कथितो मूर्तस्त्रुट्याद्योऽमूर्तसंज्ञकः । षड्भिः प्राणैर्विनाडी स्यात्तत्षष्ट्या नाडिका स्मृता ॥",
            transliteration: "ṣaḍbhiḥ prāṇair vināḍī syāt tat-ṣaṣṭyā nāḍikā smṛtā |",
            meaning: "Six prāṇas (respirations, 24 seconds) make one vināḍī (vighaṭī/pala). Sixty vināḍīs make one nāḍikā (ghaṭī, 24 minutes). Sixty nāḍikās compose one civil day (ahorātra)."
        ),
        .init(
            id: "ss-1-29",
            chapter: "Ch. I (Madhyamādhikāra)",
            verse: "29–34",
            topic: "Mahāyuga Civil Days & Revolutions",
            devanagari: "युगे सूर्यज्ञशुक्राणां खचतुष्कयमाब्धयः । शशाङ्कस्य शिलीमुखस्वराब्धयः ...",
            transliteration: "1,577,917,828 sāvana days per Mahāyuga of 4,320,000 solar years.",
            meaning: "Defines exact integer revolution counts in a Mahāyuga for Sun (4,320,000), Moon (57,753,336), Mars (2,296,832), Mercury śīghra (17,937,060), Jupiter (364,220), Venus śīghra (7,022,376), Saturn (146,568), and Rāhu (−232,238)."
        ),
        .init(
            id: "ss-2-34",
            chapter: "Ch. II (Spaṣṭādhikāra)",
            verse: "34–38",
            topic: "Pulsating Manda & Śīghra Epicycles",
            devanagari: "मन्दकेन्द्रभुजज्याघ्नं परिध्यन्तरहृतं त्रिभिः । ... युग्माजपदयोर्ज्ञेयं परिधिः स्फुटसंज्ञकः ॥",
            transliteration: "sphuṭa-paridhi interpolated between even (yugma) and odd (oja) quadrant limits.",
            meaning: "Unlike rigid Greek epicycles, Sūrya Siddhānta's epicycles expand and contract smoothly via the sine of anomaly (bhujajyā) to reproduce Keplerian eccentricity."
        ),
        .init(
            id: "ss-2-43",
            chapter: "Ch. II (Spaṣṭādhikāra)",
            verse: "43–44",
            topic: "Four-Step Iterative Graha Correction",
            devanagari: "मन्दं कर्मेकमर्केन्दोर्भौमादीनामथोच्यते । शीघ्रं मन्दं पुनर्मन्दं शीघ्रं चत्वार्यनुक्रमात् ॥",
            transliteration: "śīghraṃ mandaṃ punar mandaṃ śīghraṃ catvāry anukramāt |",
            meaning: "For Sun and Moon, a single manda step suffices. For the five star-planets, apply half śīghra, half manda, full manda (from mean), and full śīghra successively."
        ),
        .init(
            id: "ss-3-9",
            chapter: "Ch. III (Tripraśnādhikāra)",
            verse: "9–10",
            topic: "Ayanacalana (Trepidation of Equinoxes)",
            devanagari: "त्रिंशत्कृत्वो युगे भानां चक्रं प्राक्परिलम्बते । तद्गुणाद् भूदिनैर्भक्ताद् द्युगणादयनंशकाः ॥",
            transliteration: "600 complete ±27° oscillations in one Mahāyuga (7,200-year period, 54″/year).",
            meaning: "Describes the oscillating ayanāṃśa between tropical (sāyana) and sidereal (nirayana) frames, anchored to zero at Kali 3600 (499 CE / Śaka 421)."
        ),
        .init(
            id: "ss-4-1",
            chapter: "Ch. IV (Candragrahaṇādhikāra)",
            verse: "1–12",
            topic: "Mechanics of Eclipses (Grahaṇa)",
            devanagari: "छादको भास्करस्येन्दुरधःस्थो घनवद्भवेत् । भूच्छायायां विशत्येन्दुः पश्वाद्वर्धकक्ष्यागः ॥",
            transliteration: "chādako bhāskarasya indur adhaḥstho ghanavad bhavet |",
            meaning: "Explains eclipses scientifically: the Moon obscures the Sun from below during solar eclipses, while the Earth's shadow (bhūcchāyā) obscures the Moon during lunar eclipses."
        )
    ]
}
