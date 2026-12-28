import Foundation

/// Bilingual English / Kannada (ಕನ್ನಡ) localization tables for native SwiftUI views.
public enum AppLanguage: String, CaseIterable, Identifiable, Codable, Sendable {
    case english = "en"
    case kannada = "kn"

    public var id: String { rawValue }
    public var displayName: String { self == .english ? "English" : "ಕನ್ನಡ" }
}

public enum KannadaNames {
    public static let grahas: [Graha: String] = [
        .sun: "ಸೂರ್ಯ", .moon: "ಚಂದ್ರ", .mars: "ಮಂಗಳ",
        .mercury: "ಬುಧ", .jupiter: "ಗುರು (ಬೃಹಸ್ಪತಿ)", .venus: "ಶುಕ್ರ",
        .saturn: "ಶನಿ", .rahu: "ರಾಹು", .ketu: "ಕೇತು"
    ]

    public static let rashis: [String] = [
        "ಮೇಷ", "ವೃಷಭ", "ಮಿಥುನ", "ಕರ್ಕಟಕ", "ಸಿಂಹ", "ಕನ್ಯಾ",
        "ತುಲಾ", "ವೃಶ್ಚಿಕ", "ಧನು", "ಮಕರ", "ಕುಂಭ", "ಮೀನ"
    ]

    public static let nakshatras: [String] = [
        "ಅಶ್ವಿನಿ", "ಭರಣಿ", "ಕೃತ್ತಿಕಾ", "ರೋಹಿಣಿ", "ಮೃಗಶಿರಾ", "ಆರ್ದ್ರಾ",
        "ಪುನರ್ವಸು", "ಪುಷ್ಯ", "ಆಶ್ಲೇಷಾ", "ಮಘಾ", "ಪೂರ್ವ ಫಾಲ್ಗುಣಿ", "ಉತ್ತರ ಫಾಲ್ಗುಣಿ",
        "ಹಸ್ತ", "ಚಿತ್ರಾ", "ಸ್ವಾತಿ", "ವಿಶಾಖಾ", "ಅನುರಾಧಾ", "ಜ್ಯೇಷ್ಠಾ",
        "ಮೂಲ", "ಪೂರ್ವಾಷಾಢಾ", "ಉತ್ತರಾಷಾಢಾ", "ಶ್ರವಣ", "ಧನಿಷ್ಠಾ", "ಶತಭಿಷಾ",
        "ಪೂರ್ವ ಭಾದ್ರಪದ", "ಉತ್ತರ ಭಾದ್ರಪದ", "ರೇವತಿ"
    ]

    public static let tithis: [String] = [
        "ಪ್ರತಿಪತ್", "ದ್ವಿತೀಯಾ", "ತೃತೀಯಾ", "ಚತುರ್ಥೀ", "ಪಂಚಮೀ",
        "ಷಷ್ಠೀ", "ಸಪ್ತಮೀ", "ಅಷ್ಟಮೀ", "ನವಮೀ", "ದಶಮೀ",
        "ಏಕಾದಶೀ", "ದ್ವಾದಶೀ", "ತ್ರಯೋದಶೀ", "ಚತುರ್ದಶೀ", "ಪೂರ್ಣಿಮಾ", "ಅಮಾವಾಸ್ಯೆ"
    ]

    public static let varas: [String] = [
        "ರವಿವಾರ", "ಸೋಮವಾರ", "ಮಂಗಳವಾರ", "ಬುಧವಾರ", "ಗುರುವಾರ", "ಶುಕ್ರವಾರ", "ಶನಿವಾರ"
    ]

    public static let masas: [String] = [
        "ಚೈತ್ರ", "ವೈಶಾಖ", "ಜ್ಯೇಷ್ಠ", "ಆಷಾಢ", "ಶ್ರಾವಣ", "ಭಾದ್ರಪದ",
        "ಆಶ್ವಿನ", "ಕಾರ್ತಿಕ", "ಮಾರ್ಗಶಿರ", "ಪುಷ್ಯ", "ಮಾಘ", "ಫಾಲ್ಗುಣ"
    ]

    public static let rtus: [String] = [
        "ವಸಂತ ಋತು", "ಗ್ರೀಷ್ಮ ಋತು", "ವರ್ಷಾ ಋತು", "ಶರದ್ ಋತು", "ಹೇಮಂತ ಋತು", "ಶಿಶಿರ ಋತು"
    ]

    public static func title(for engine: CalculationEngine, lang: AppLanguage) -> String {
        guard lang == .kannada else { return engine.shortTitle }
        switch engine {
        case .suryaSiddhanta: return "ಸೂರ್ಯ ಸಿದ್ಧಾಂತ"
        case .drgganita: return "ದೃಗ್ಗಣಿತ"
        case .compare: return "ತುಲನೆ"
        }
    }
}
