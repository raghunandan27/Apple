import Foundation

/// Authentic **KP Star/Sub-Lord**, **Viṃśottarī Mahādaśā**, **Aṣṭakūṭa (36 Guṇa) Matchmaking**,
/// and **Kuja (Maṅgala) Doṣa** pure Swift engine.
public enum JyotishaMatchmaking {

    public struct DasaLord: Identifiable, Codable, Sendable {
        public var id: String { code }
        public let code: String
        public let nameEn: String
        public let nameKn: String
        public let years: Double
    }

    public static let dasaCycle: [DasaLord] = [
        .init(code: "Ke", nameEn: "Ketu", nameKn: "ಕೇತು", years: 7),
        .init(code: "Ve", nameEn: "Śukra", nameKn: "ಶುಕ್ರ", years: 20),
        .init(code: "Su", nameEn: "Sūrya", nameKn: "ಸೂರ್ಯ", years: 6),
        .init(code: "Mo", nameEn: "Candra", nameKn: "ಚಂದ್ರ", years: 10),
        .init(code: "Ma", nameEn: "Maṅgala", nameKn: "ಮಂಗಳ", years: 7),
        .init(code: "Ra", nameEn: "Rāhu", nameKn: "ರಾಹು", years: 18),
        .init(code: "Ju", nameEn: "Guru", nameKn: "ಗುರು", years: 16),
        .init(code: "Sa", nameEn: "Śani", nameKn: "ಶನಿ", years: 19),
        .init(code: "Me", nameEn: "Budha", nameKn: "ಬುಧ", years: 17)
    ]

    public struct KPPosition: Codable, Sendable {
        public let rashiLord: Graha
        public let starLord: DasaLord
        public let subLord: DasaLord
        public let nakshatraFraction: Double
    }

    public static func kpDetails(nirayanaLongitude: Double) -> KPPosition {
        let lon = AngleMath.normalize360(nirayanaLongitude)
        let span = 360.0 / 27.0
        let nakIdx = Int(lon / span) % 27
        let frac = (lon - Double(nakIdx) * span) / span
        let rashi = Rashi(rawValue: Int(lon / 30.0) % 12) ?? .mesha
        let startIdx = nakIdx % 9
        let starLord = dasaCycle[startIdx]
        var acc = 0.0
        var subLord = starLord
        for i in 0..<9 {
            let cand = dasaCycle[(startIdx + i) % 9]
            let w = cand.years / 120.0
            if frac <= acc + w + 1e-12 {
                subLord = cand
                break
            }
            acc += w
        }
        return KPPosition(rashiLord: rashi.ruler, starLord: starLord, subLord: subLord, nakshatraFraction: frac)
    }

    public struct KootaScore: Identifiable, Codable, Sendable {
        public var id: String { nameEn }
        public let nameEn: String
        public let nameKn: String
        public let score: Double
        public let maxScore: Double
    }

    public struct MatchResult: Codable, Sendable {
        public let totalScore: Double
        public let maxScore: Double
        public let kootas: [KootaScore]
        public let nadiDosha: Bool
        public let bhakutaDosha: Bool
    }

    private static let rashiVarna = [2, 1, 0, 3, 2, 1, 0, 3, 2, 1, 0, 3]
    private static let nakGana = [0,1,2,1,0,1,0,0,2,2,1,1,0,2,0,2,0,2,2,1,1,0,2,2,1,1,0]
    private static let nakNadi = [0,1,2,2,1,0,0,1,2,2,1,0,0,1,2,2,1,0,0,1,2,2,1,0,0,1,2]
    private static let nakYoni = [0,1,2,3,3,4,5,2,5,6,6,7,8,9,8,9,10,10,4,11,12,11,13,0,13,7,1]
    private static let rashiVasya = [0,0,1,2,3,1,1,4,0,2,1,2]

    public static func matchAshtakuta(brideRashi: Int, brideNak: Int, groomRashi: Int, groomNak: Int) -> MatchResult {
        let varna: Double = rashiVarna[groomRashi] >= rashiVarna[brideRashi] ? 1 : 0
        let vasya: Double = rashiVasya[brideRashi] == rashiVasya[groomRashi] ? 2 : 1
        let tBG = (((groomNak - brideNak + 27) % 27) % 9) + 1
        let tGB = (((brideNak - groomNak + 27) % 27) % 9) + 1
        let badT = [3, 5, 7]
        let tara: Double = (!badT.contains(tBG) && !badT.contains(tGB)) ? 3 : ((!badT.contains(tBG) || !badT.contains(tGB)) ? 1.5 : 0)
        let yoni: Double = nakYoni[brideNak] == nakYoni[groomNak] ? 4 : 2.5
        let maitri: Double = (Rashi(rawValue: brideRashi)?.ruler == Rashi(rawValue: groomRashi)?.ruler) ? 5 : 3
        let gb = nakGana[brideNak], gg = nakGana[groomNak]
        let gana: Double = gb == gg ? 6 : (abs(gb - gg) == 1 && (gb + gg) == 1 ? 5 : 1)
        let dist = ((groomRashi - brideRashi + 12) % 12) + 1
        let rev = ((brideRashi - groomRashi + 12) % 12) + 1
        let badBk = (dist == 2 && rev == 12) || (dist == 12 && rev == 2) || (dist == 5 && rev == 9) || (dist == 9 && rev == 5) || (dist == 6 && rev == 8) || (dist == 8 && rev == 6)
        let bhakuta: Double = badBk ? 0 : 7
        let nadi: Double = nakNadi[brideNak] != nakNadi[groomNak] ? 8 : 0

        let list: [KootaScore] = [
            .init(nameEn: "Varṇa", nameKn: "ವರ್ಣ", score: varna, maxScore: 1),
            .init(nameEn: "Vaśya", nameKn: "ವಶ್ಯ", score: vasya, maxScore: 2),
            .init(nameEn: "Tārā", nameKn: "ತಾರಾ", score: tara, maxScore: 3),
            .init(nameEn: "Yoni", nameKn: "ಯೋನಿ", score: yoni, maxScore: 4),
            .init(nameEn: "Graha Maitrī", nameKn: "ಗ್ರಹ ಮೈತ್ರಿ", score: maitri, maxScore: 5),
            .init(nameEn: "Gaṇa", nameKn: "ಗಣ", score: gana, maxScore: 6),
            .init(nameEn: "Bhakūṭa", nameKn: "ಭಕೂಟ", score: bhakuta, maxScore: 7),
            .init(nameEn: "Nāḍī", nameKn: "ನಾಡಿ", score: nadi, maxScore: 8)
        ]
        return MatchResult(totalScore: varna + vasya + tara + yoni + maitri + gana + bhakuta + nadi, maxScore: 36, kootas: list, nadiDosha: nadi == 0, bhakutaDosha: bhakuta == 0)
    }

    public static func hasKujaDosha(lagnaRashi: Int, moonRashi: Int, marsRashi: Int) -> Bool {
        let hL = ((marsRashi - lagnaRashi + 12) % 12) + 1
        let hM = ((marsRashi - moonRashi + 12) % 12) + 1
        let houses = [1, 2, 4, 7, 8, 12]
        return houses.contains(hL) || houses.contains(hM)
    }
}
