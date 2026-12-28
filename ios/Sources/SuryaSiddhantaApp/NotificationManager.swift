import Foundation
import UserNotifications
import Observation
import SuryaSiddhantaCore

/// 100% Offline, zero-server **Local Notification Scheduler** using `UNUserNotificationCenter`.
/// Automatically queues up to 60 upcoming alerts (leaving headroom under Apple's 64-pending limit):
/// - Daily morning Pañcāṅga digest (Tithi, Nakṣatra, Aruṇodaya, Rāhu Kāla)
/// - Mādhva Ekādaśī & Dvādaśī Pāraṇa alerts (evening before + morning status + Pāraṇa start)
/// - Rāhu Kāla 10-minute advance warning
/// - Upcoming Mādhva Festivals, Ārādhanās & Amāvāsyā Tarpaṇa reminders
@Observable
final class NotificationManager {
    var isAuthorized: Bool = false
    var dailyDigestEnabled: Bool = true
    var ekadashiAlertsEnabled: Bool = true
    var rahuKalaAlertsEnabled: Bool = true
    var festivalAlertsEnabled: Bool = true
    var digestHour: Int = 6
    var digestMinute: Int = 0
    var statusText: String = "Tap Enable to schedule offline alerts"

    private let center = UNUserNotificationCenter.current()

    func requestPermissionAndSchedule(state: AppState) {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, err in
            Task { @MainActor in
                guard let self else { return }
                self.isAuthorized = granted
                if granted {
                    self.scheduleAll(state: state)
                } else {
                    self.statusText = err?.localizedDescription ?? "Notifications denied in iOS Settings."
                }
            }
        }
    }

    func scheduleAll(state: AppState) {
        center.removeAllPendingNotificationRequests()
        let isKn = state.language == .kannada
        let loc = state.selectedLocation
        let eng: CalculationEngine = state.selectedEngine == .drgganita ? .drgganita : .suryaSiddhanta
        let now = Date()
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = loc.timeZone
        var count = 0
        let maxTotal = 60

        func enqueue(id: String, title: String, body: String, at fireDate: Date) {
            guard count < maxTotal, fireDate > now else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
            count += 1
        }

        // 1. Next 14 days: Daily Morning Pañcāṅga & Rāhu Kāla 10m warning
        for dayOffset in 0..<14 {
            guard let base = cal.date(byAdding: .day, value: dayOffset, to: cal.startOfDay(for: now)),
                  let noon = cal.date(byAdding: .hour, value: 12, to: base) else { continue }
            let snap = PanchangaCalculator.snapshot(date: noon, location: loc, engine: eng, applyBija: state.applyBija)

            if dailyDigestEnabled,
               let fire = cal.date(bySettingHour: digestHour, minute: digestMinute, second: 0, of: base) {
                let title = isKn ? "ಇಂದಿನ ಪಂಚಾಂಗ • \(loc.name)" : "Daily Pañcāṅga • \(loc.name)"
                let rahuTxt = snap.specialWindows.first(where: { $0.name == "Rāhu Kāla" })
                    .map { "\(state.formattedTime($0.start))–\(state.formattedTime($0.end))" } ?? ""
                let body = "\(snap.tithi.name) • \(snap.nakshatra.name) • \(isKn ? "ರಾಹುಕಾಲ" : "Rāhu") \(rahuTxt)"
                enqueue(id: "daily-\(dayOffset)", title: title, body: body, at: fire)
            }

            if rahuKalaAlertsEnabled,
               let rahu = snap.specialWindows.first(where: { $0.name == "Rāhu Kāla" }) {
                let warnAt = rahu.start.addingTimeInterval(-10 * 60)
                let title = isKn ? "ರಾಹುಕಾಲ ಇನ್ನು 10 ನಿಮಿಷಗಳಲ್ಲಿ" : "Rāhu Kāla in 10 minutes"
                let body = "\(state.formattedTime(rahu.start)) – \(state.formattedTime(rahu.end)) (\(loc.name))"
                enqueue(id: "rahu-\(dayOffset)", title: title, body: body, at: warnAt)
            }
        }

        // 2. Upcoming 45 days: Mādhva Ekādaśī & Dvādaśī Pāraṇa
        if ekadashiAlertsEnabled {
            let eks = MadhvaPanchanga.upcomingEkadashis(from: now, days: 45, location: loc, engine: eng, applyBija: state.applyBija)
            for (i, ek) in eks.prefix(6).enumerated() {
                // Evening before (Daśamī reminder at 18:00)
                let eve = cal.date(byAdding: .day, value: -1, to: cal.startOfDay(for: ek.date))
                    .flatMap { cal.date(bySettingHour: 18, minute: 0, second: 0, of: $0) }
                if let eve {
                    enqueue(
                        id: "ek-eve-\(i)",
                        title: isKn ? "ನಾಳೆ ಏಕಾದಶೀ ಸಿದ್ಧತೆ (ದಶಮೀ)" : "Ekādaśī Tomorrow (\(ek.paksha))",
                        body: isKn ? ek.status.kannadaLabel : ek.status.rawValue,
                        at: eve
                    )
                }
                // Morning status at 05:30
                if let morn = cal.date(bySettingHour: 5, minute: 30, second: 0, of: cal.startOfDay(for: ek.date)) {
                    enqueue(
                        id: "ek-morn-\(i)",
                        title: isKn ? ek.status.kannadaLabel : ek.status.rawValue,
                        body: isKn ? ek.noteKn : ek.noteEn,
                        at: morn
                    )
                }
                // Dvādaśī Pāraṇa start
                if let ps = ek.paranaStart {
                    enqueue(
                        id: "ek-parana-\(i)",
                        title: isKn ? "ದ್ವಾದಶೀ ಪಾರಣಾ ಕಾಲ ಆರಂಭ" : "Dvādaśī Pāraṇa Window Open",
                        body: ek.paranaEnd.map { "Ends \(state.formattedTime($0))" } ?? "Hari Vāsara ended.",
                        at: ps
                    )
                }
            }
        }

        // 3. Upcoming Mādhva Festivals & Ārādhanā (morning of at 06:30)
        if festivalAlertsEnabled {
            let fests = MadhvaFestivals.upcoming(from: now, days: 180, location: loc, engine: eng, applyBija: state.applyBija)
            for (i, ev) in fests.prefix(12).enumerated() {
                if let fire = cal.date(bySettingHour: 6, minute: 30, second: 0, of: cal.startOfDay(for: ev.date)) {
                    enqueue(
                        id: "fest-\(i)",
                        title: isKn ? ev.nameKn : ev.nameEn,
                        body: "\(ev.category) • \(loc.name)",
                        at: fire
                    )
                }
            }
        }

        statusText = isKn
            ? "\(count) ಆಫ್‌ಲೈನ್ ಅಧಿಸೂಚನೆಗಳನ್ನು ಹೊಂದಿಸಲಾಗಿದೆ."
            : "Scheduled \(count) offline reminders."
    }
}
