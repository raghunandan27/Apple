import Foundation
import SwiftUI
import Observation
import SuryaSiddhantaCore

@Observable
final class AppState {
    var selectedEngine: CalculationEngine = .suryaSiddhanta
    var selectedLocation: GeoLocation = LocationCatalog.udupi
    let locationManager = LocationManager()
    let notificationManager = NotificationManager()
    var janmaNakIndex: Int = 3 // Rohiṇī default (editable & persisted via UI)
    var janmaRashiIndex: Int = 1 // Vṛṣabha default
    var selectedDate: Date = Date()
    var theme: AppTheme = .observatory
    var language: AppLanguage = .english
    var madhvaMode: Bool = true
    var showSanskrit: Bool = true
    var applyBija: Bool = false
    var useSineTable: Bool = true
    var ssAyanamsa: AyanamsaMode = .suryaSiddhantaTrepidation
    var drkAyanamsa: AyanamsaMode = .lahiriChitrapaksha
    var selectedGrahaForLab: Graha = .mars
    var chartStyle: KundaliStyle = .southIndian
    var useGhatiForTimes: Bool = true

    enum KundaliStyle: String, CaseIterable, Identifiable {
        case southIndian = "South Indian"
        case northIndian = "North Indian"
        var id: String { rawValue }
    }

    var palette: ThemePalette { ThemePalette.forTheme(theme) }

    var comparison: ComparisonSnapshot {
        PanchangaCalculator.compare(
            date: selectedDate,
            location: selectedLocation,
            ssAyanamsa: ssAyanamsa,
            drkAyanamsa: drkAyanamsa,
            applyBija: applyBija,
            useSineTable: useSineTable
        )
    }

    var activeSnapshot: PanchangaSnapshot {
        let comp = comparison
        return selectedEngine == .drgganita ? comp.drgganita : comp.suryaSiddhanta
    }

    func formattedTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeZone = selectedLocation.timeZone
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    func formattedTimeWithSec(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeZone = selectedLocation.timeZone
        f.dateFormat = "HH:mm:ss"
        return f.string(from: date)
    }

    func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeZone = selectedLocation.timeZone
        f.dateFormat = "dd MMM yyyy"
        return f.string(from: date)
    }
}
