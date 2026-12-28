import Foundation

/// Curated classical Indian prime-meridian sites and modern global observatories.
public enum LocationCatalog {
    public static let defaultLocation = ujjain

    public static let ujjain = GeoLocation(
        id: "ujjain",
        name: "Ujjain",
        sanskritLabel: "अवन्ती (प्रधानरेखा)",
        latitude: 23.1765,
        longitude: 75.7885,
        timeZoneIdentifier: "Asia/Kolkata",
        region: "India • Classical Prime Meridian"
    )

    public static let udupi = GeoLocation(
        id: "udupi",
        name: "Udupi",
        sanskritLabel: "उडुपी (श्रीकृष्णमठः)",
        latitude: 13.3409,
        longitude: 74.7421,
        timeZoneIdentifier: "Asia/Kolkata",
        region: "India • Mādhva Pīṭha"
    )

    public static let mantralayam = GeoLocation(
        id: "mantralayam",
        name: "Mantralayam",
        sanskritLabel: "मन्त्रालयः",
        latitude: 15.9447,
        longitude: 77.4254,
        timeZoneIdentifier: "Asia/Kolkata",
        region: "India • Rāghavendra Maṭha"
    )

    public static let pajaka = GeoLocation(
        id: "pajaka",
        name: "Pajaka Kṣetra",
        sanskritLabel: "पाजकक्षेत्रम्",
        latitude: 13.2846,
        longitude: 74.7779,
        timeZoneIdentifier: "Asia/Kolkata",
        region: "India • Śrī Madhvācārya Birthplace"
    )

    public static let all: [GeoLocation] = [
        udupi,
        ujjain,
        mantralayam,
        pajaka,
        GeoLocation(
            id: "bengaluru",
            name: "Bengaluru",
            sanskritLabel: "बेङ्गलूरु",
            latitude: 12.9716,
            longitude: 77.5946,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "varanasi",
            name: "Varanasi",
            sanskritLabel: "काशी",
            latitude: 25.3176,
            longitude: 82.9739,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "mysuru",
            name: "Mysuru",
            sanskritLabel: "महिषूरु",
            latitude: 12.2958,
            longitude: 76.6394,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "kanchipuram",
            name: "Kanchipuram",
            sanskritLabel: "काञ्चीपुरम्",
            latitude: 12.8342,
            longitude: 79.7036,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "kurukshetra",
            name: "Kurukshetra",
            sanskritLabel: "कुरुक्षेत्रम्",
            latitude: 29.9695,
            longitude: 76.8783,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "delhi",
            name: "New Delhi",
            sanskritLabel: "इन्द्रप्रस्थम्",
            latitude: 28.6139,
            longitude: 77.2090,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "mumbai",
            name: "Mumbai",
            sanskritLabel: "मुम्बई",
            latitude: 19.0760,
            longitude: 72.8777,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "chennai",
            name: "Chennai",
            sanskritLabel: "चेन्नै",
            latitude: 13.0827,
            longitude: 80.2707,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "kolkata",
            name: "Kolkata",
            sanskritLabel: "कोलकाता",
            latitude: 22.5726,
            longitude: 88.3639,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "hyderabad",
            name: "Hyderabad",
            sanskritLabel: "भाग्यनगरम्",
            latitude: 17.3850,
            longitude: 78.4867,
            timeZoneIdentifier: "Asia/Kolkata",
            region: "India"
        ),
        GeoLocation(
            id: "kathmandu",
            name: "Kathmandu",
            sanskritLabel: "कान्तिपुरम्",
            latitude: 27.7172,
            longitude: 85.3240,
            timeZoneIdentifier: "Asia/Kathmandu",
            region: "Nepal"
        ),
        GeoLocation(
            id: "london",
            name: "London",
            sanskritLabel: nil,
            latitude: 51.5072,
            longitude: -0.1276,
            timeZoneIdentifier: "Europe/London",
            region: "UK"
        ),
        GeoLocation(
            id: "new_york",
            name: "New York",
            sanskritLabel: nil,
            latitude: 40.7128,
            longitude: -74.0060,
            timeZoneIdentifier: "America/New_York",
            region: "USA"
        ),
        GeoLocation(
            id: "san_francisco",
            name: "San Francisco",
            sanskritLabel: nil,
            latitude: 37.7749,
            longitude: -122.4194,
            timeZoneIdentifier: "America/Los_Angeles",
            region: "USA"
        ),
        GeoLocation(
            id: "tokyo",
            name: "Tokyo",
            sanskritLabel: nil,
            latitude: 35.6762,
            longitude: 139.6503,
            timeZoneIdentifier: "Asia/Tokyo",
            region: "Japan"
        ),
        GeoLocation(
            id: "sydney",
            name: "Sydney",
            sanskritLabel: nil,
            latitude: -33.8688,
            longitude: 151.2093,
            timeZoneIdentifier: "Australia/Sydney",
            region: "Australia"
        )
    ]
}
