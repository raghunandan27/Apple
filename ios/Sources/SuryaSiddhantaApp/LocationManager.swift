import Foundation
import CoreLocation
import Observation
import SuryaSiddhantaCore

/// Live GPS manager using CoreLocation (`CLLocationManager`) to automatically capture
/// exact latitude, longitude, and reverse-geocoded place name for local Sunrise,
/// Lagna, Ghaṭī–Vighaṭī Iṣṭakāla, and Mādhva Ekādaśī Nirṇaya.
@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    var liveLocation: GeoLocation?
    var statusMessage: String = "Tap GPS to detect your current location"
    var isLocating: Bool = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func requestCurrentLocation() {
        isLocating = true
        statusMessage = "Acquiring GPS coordinates..."
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            isLocating = false
            statusMessage = "Location permission denied. Select a city manually."
        @unknown default:
            isLocating = false
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            if isLocating { manager.requestLocation() }
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else {
            isLocating = false
            return
        }
        let lat = loc.coordinate.latitude
        let lon = loc.coordinate.longitude
        let tz = TimeZone.current.identifier
        geocoder.reverseGeocodeLocation(loc) { [weak self] placemarks, _ in
            let city = placemarks?.first?.locality ?? placemarks?.first?.name ?? "Live GPS"
            let country = placemarks?.first?.country ?? "Current Location"
            let geo = GeoLocation(
                id: "live_gps",
                name: city,
                sanskritLabel: "प्रत्यक्षस्थानम्",
                latitude: lat,
                longitude: lon,
                timeZoneIdentifier: tz,
                region: String(format: "%@ • Live GPS (%.2f°, %.2f°)", country, lat, lon)
            )
            Task { @MainActor in
                self?.liveLocation = geo
                self?.isLocating = false
                self?.statusMessage = "GPS locked: \(city)"
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLocating = false
        statusMessage = "GPS error: \(error.localizedDescription)"
    }
}
