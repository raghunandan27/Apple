import Foundation

/// Modern observational **Dṛggaṇita (Dṛk)** astronomical engine.
/// Uses J2000.0 analytical orbital elements with Kepler solver for the planets,
/// truncated Meeus/ELP-2000 lunar series (longitude, latitude & node),
/// modern obliquity & equation of time, and refraction-corrected NOAA sunrise/sunset.
public enum DrgganitaEngine {

    // MARK: - Time Scales

    public static func julianCenturiesJ2000(jd: Double) -> Double {
        (jd - 2_451_545.0) / 36_525.0
    }

    public static func obliquityDeg(jd: Double) -> Double {
        let t = julianCenturiesJ2000(jd: jd)
        return 23.43929111 - 0.013004167 * t - 1.63889e-7 * t * t + 5.03611e-7 * t * t * t
    }

    // MARK: - Ayanāṃśa (Modern Precession)

    public static func ayanamsa(julianDay jd: Double, mode: AyanamsaMode) -> Double {
        if mode == .suryaSiddhantaTrepidation {
            return SuryaSiddhantaEngine.ayanamsa(julianDay: jd, mode: .suryaSiddhantaTrepidation)
        }
        let t = julianCenturiesJ2000(jd: jd)
        switch mode {
        case .lahiriChitrapaksha:
            // IAU / Indian Astronomical Ephemeris Chitrapakṣa (23°51′25.5″ at J2000.0)
            return 23.8570923 + 1.396971372 * t + 0.0003086 * t * t
        case .revatiPaksha:
            return 19.65 + 1.396971372 * t
        case .raman:
            return 22.411944 + 1.396971372 * t
        case .krishnamurti:
            return 23.758056 + 1.396971372 * t
        case .suryaSiddhantaTrepidation:
            return 23.8570923 + 1.396971372 * t
        }
    }

    // MARK: - Kepler Equation Solver

    private static func solveKepler(meanAnomalyDeg: Double, eccentricity e: Double) -> Double {
        let mRad = AngleMath.normalize360(meanAnomalyDeg) * AngleMath.deg2rad
        var E = mRad + e * sin(mRad) * (1.0 + e * cos(mRad))
        for _ in 0..<8 {
            let delta = (E - e * sin(E) - mRad) / (1.0 - e * cos(E))
            E -= delta
            if abs(delta) < 1e-11 { break }
        }
        return E
    }

    // MARK: - Heliocentric J2000 Orbital Elements (Standish / Meeus)

    private struct OrbitalElements {
        let a: Double   // semi-major axis (AU)
        let e: Double   // eccentricity
        let i: Double   // inclination (deg)
        let L: Double   // mean longitude (deg)
        let wBar: Double // longitude of perihelion (deg)
        let omega: Double // longitude of ascending node (deg)
    }

    private static func elements(for graha: Graha, t: Double) -> OrbitalElements? {
        switch graha {
        case .mercury:
            return .init(
                a: 0.38709893,
                e: 0.20563069 + 0.00002527 * t,
                i: 7.00487 - 0.00595 * t,
                L: AngleMath.normalize360(252.25084 + 149_472.67411 * t),
                wBar: AngleMath.normalize360(77.45645 + 1.55647 * t),
                omega: AngleMath.normalize360(48.33167 + 1.18521 * t)
            )
        case .venus:
            return .init(
                a: 0.72333199,
                e: 0.00677323 - 0.00004938 * t,
                i: 3.39471 - 0.00079 * t,
                L: AngleMath.normalize360(181.97973 + 58_517.81539 * t),
                wBar: AngleMath.normalize360(131.53298 + 1.40223 * t),
                omega: AngleMath.normalize360(76.68069 + 0.90112 * t)
            )
        case .mars:
            return .init(
                a: 1.52366231,
                e: 0.09341233 + 0.00011902 * t,
                i: 1.85061 - 0.00813 * t,
                L: AngleMath.normalize360(355.45332 + 19_140.29930 * t),
                wBar: AngleMath.normalize360(336.04084 + 1.84104 * t),
                omega: AngleMath.normalize360(49.57854 + 0.77100 * t)
            )
        case .jupiter:
            return .init(
                a: 5.20336301,
                e: 0.04839266 - 0.00012880 * t,
                i: 1.30530 - 0.00184 * t,
                L: AngleMath.normalize360(34.40438 + 3_034.90567 * t),
                wBar: AngleMath.normalize360(14.75385 + 1.61266 * t),
                omega: AngleMath.normalize360(100.55615 + 1.01049 * t)
            )
        case .saturn:
            return .init(
                a: 9.53707032,
                e: 0.05415060 - 0.00036762 * t,
                i: 2.48446 + 0.00194 * t,
                L: AngleMath.normalize360(49.94432 + 1_222.11385 * t),
                wBar: AngleMath.normalize360(92.43194 + 1.96376 * t),
                omega: AngleMath.normalize360(113.71504 + 0.87709 * t)
            )
        default:
            return nil
        }
    }

    private static func heliocentricXYZ(el: OrbitalElements) -> (x: Double, y: Double, z: Double, r: Double) {
        let M = el.L - el.wBar
        let E = solveKepler(meanAnomalyDeg: M, eccentricity: el.e)
        let xv = el.a * (cos(E) - el.e)
        let yv = el.a * sqrt(1.0 - el.e * el.e) * sin(E)
        let v = atan2(yv, xv)
        let r = sqrt(xv * xv + yv * yv)
        let w = (el.wBar - el.omega) * AngleMath.deg2rad
        let o = el.omega * AngleMath.deg2rad
        let inc = el.i * AngleMath.deg2rad
        let u = v + w
        let x = r * (cos(o) * cos(u) - sin(o) * sin(u) * cos(inc))
        let y = r * (sin(o) * cos(u) + cos(o) * sin(u) * cos(inc))
        let z = r * sin(u) * sin(inc)
        return (x, y, z, r)
    }

    private static func earthHeliocentricXYZ(jd: Double) -> (x: Double, y: Double, z: Double, r: Double, sunLon: Double, sunMean: Double) {
        let t = julianCenturiesJ2000(jd: jd)
        let L0 = AngleMath.normalize360(280.46646 + 36_000.76983 * t + 0.0003032 * t * t)
        let M = AngleMath.normalize360(357.52911 + 35_999.05029 * t - 0.0001537 * t * t)
        let e = 0.016708634 - 0.000042037 * t - 0.0000001267 * t * t
        let C = (1.914602 - 0.004817 * t - 0.000014 * t * t) * AngleMath.sinDeg(M)
            + (0.019993 - 0.000101 * t) * AngleMath.sinDeg(2.0 * M)
            + 0.000289 * AngleMath.sinDeg(3.0 * M)
        let trueLon = AngleMath.normalize360(L0 + C)
        let nu = M + C
        let r = (1.000001018 * (1.0 - e * e)) / (1.0 + e * AngleMath.cosDeg(nu))
        // Nutation in longitude (abbreviated)
        let omega = 125.04 - 1_934.136 * t
        let appLon = AngleMath.normalize360(trueLon - 0.00569 - 0.00478 * AngleMath.sinDeg(omega))
        let earthLon = AngleMath.normalize360(trueLon + 180.0)
        return (r * AngleMath.cosDeg(earthLon), r * AngleMath.sinDeg(earthLon), 0.0, r, appLon, L0)
    }

    // MARK: - High-Precision Lunar Series (Meeus Ch. 47 Truncated ELP-2000)

    private static func moonPosition(jd: Double) -> (sayanaLon: Double, meanLon: Double, lat: Double, diamArcMin: Double) {
        let t = julianCenturiesJ2000(jd: jd)
        let Lp = AngleMath.normalize360(218.3164477 + 481_267.88123421 * t - 0.0015786 * t * t)
        let D = AngleMath.normalize360(297.8501921 + 445_267.1114034 * t - 0.0018819 * t * t)
        let M = AngleMath.normalize360(357.5291092 + 35_999.0502909 * t - 0.0001536 * t * t)
        let Mp = AngleMath.normalize360(134.9633964 + 477_198.8675055 * t + 0.0087414 * t * t)
        let F = AngleMath.normalize360(93.2720950 + 483_202.0175233 * t - 0.0036539 * t * t)
        let E = 1.0 - 0.002516 * t - 0.0000074 * t * t

        // Longitude periodic terms (1e-6 deg)
        let dL: Double =
            6.288774 * AngleMath.sinDeg(Mp)
            + 1.274027 * AngleMath.sinDeg(2 * D - Mp)
            + 0.658314 * AngleMath.sinDeg(2 * D)
            + 0.213618 * AngleMath.sinDeg(2 * Mp)
            - 0.185116 * E * AngleMath.sinDeg(M)
            - 0.114332 * AngleMath.sinDeg(2 * F)
            + 0.058793 * AngleMath.sinDeg(2 * D - 2 * Mp)
            + 0.057066 * E * AngleMath.sinDeg(2 * D - M - Mp)
            + 0.053322 * AngleMath.sinDeg(2 * D + Mp)
            + 0.045758 * E * AngleMath.sinDeg(2 * D - M)
            - 0.040923 * E * AngleMath.sinDeg(M - Mp)
            - 0.034720 * AngleMath.sinDeg(D)
            - 0.030383 * E * AngleMath.sinDeg(M + Mp)
            + 0.015327 * AngleMath.sinDeg(2 * D - 2 * F)
            - 0.012528 * AngleMath.sinDeg(Mp + 2 * F)
            + 0.010980 * AngleMath.sinDeg(Mp - 2 * F)
            + 0.010675 * AngleMath.sinDeg(4 * D - Mp)
            + 0.010034 * AngleMath.sinDeg(3 * Mp)
            + 0.008548 * AngleMath.sinDeg(4 * D - 2 * Mp)
            - 0.007888 * E * AngleMath.sinDeg(2 * D + M - Mp)

        // Latitude periodic terms
        let lat: Double =
            5.128122 * AngleMath.sinDeg(F)
            + 0.280602 * AngleMath.sinDeg(Mp + F)
            + 0.277693 * AngleMath.sinDeg(Mp - F)
            + 0.173237 * AngleMath.sinDeg(2 * D - F)
            + 0.055413 * AngleMath.sinDeg(2 * D - Mp + F)
            + 0.046271 * AngleMath.sinDeg(2 * D - Mp - F)
            + 0.032573 * AngleMath.sinDeg(2 * D + F)
            + 0.017198 * AngleMath.sinDeg(2 * Mp + F)

        // Distance (km) for apparent angular diameter
        let distKm = 385_000.56
            - 20_905.355 * AngleMath.cosDeg(Mp)
            - 3_699.111 * AngleMath.cosDeg(2 * D - Mp)
            - 2_955.968 * AngleMath.cosDeg(2 * D)
            - 569.925 * AngleMath.cosDeg(2 * Mp)
        let diamArcMin = 2.0 * AngleMath.asinDeg(1_737.4 / distKm) * 60.0

        let omega = 125.04 - 1_934.136 * t
        let nutation = -0.00478 * AngleMath.sinDeg(omega)
        return (AngleMath.normalize360(Lp + dL + nutation), Lp, lat, diamArcMin)
    }

    private static func rahuLongitude(jd: Double) -> Double {
        let t = julianCenturiesJ2000(jd: jd)
        return AngleMath.normalize360(125.0445479 - 1_934.1362891 * t + 0.0020754 * t * t)
    }

    // MARK: - Raw Geocentric Position

    private static func rawGeocentric(for graha: Graha, jd: Double) -> (sayana: Double, mean: Double, lat: Double, diamArcMin: Double) {
        let t = julianCenturiesJ2000(jd: jd)
        let earth = earthHeliocentricXYZ(jd: jd)

        switch graha {
        case .sun:
            let diamArcMin = 31.987 / earth.r
            return (earth.sunLon, earth.sunMean, 0.0, diamArcMin)
        case .moon:
            let m = moonPosition(jd: jd)
            return (m.sayanaLon, m.meanLon, m.lat, m.diamArcMin)
        case .rahu:
            let r = rahuLongitude(jd: jd)
            return (r, r, 0.0, 0.0)
        case .ketu:
            let k = AngleMath.normalize360(rahuLongitude(jd: jd) + 180.0)
            return (k, k, 0.0, 0.0)
        default:
            guard let el = elements(for: graha, t: t) else { return (0, 0, 0, 0) }
            let p = heliocentricXYZ(el: el)
            let dx = p.x - earth.x
            let dy = p.y - earth.y
            let dz = p.z - earth.z
            let dist = sqrt(dx * dx + dy * dy + dz * dz)
            let lon = AngleMath.normalize360(AngleMath.atan2Deg(dy, dx))
            let lat = AngleMath.asinDeg(dz / dist)
            let diam = (SuryaSiddhantaConstants.meanDiameterArcMin[graha] ?? 0.2) / max(0.25, dist)
            return (lon, el.L, lat, diam)
        }
    }

    public static func truePosition(
        for graha: Graha,
        julianDay jd: Double,
        ayanamsaMode: AyanamsaMode = .lahiriChitrapaksha
    ) -> GrahaPosition {
        let now = rawGeocentric(for: graha, jd: jd)
        let next = rawGeocentric(for: graha, jd: jd + 0.05)
        let ayan = ayanamsa(julianDay: jd, mode: ayanamsaMode)
        let nirNow = AngleMath.normalize360(now.sayana - ayan)
        let nirNext = AngleMath.normalize360(next.sayana - ayanamsa(julianDay: jd + 0.05, mode: ayanamsaMode))
        let dailyMotion = AngleMath.signedDelta(nirNext, nirNow) / 0.05

        return GrahaPosition(
            graha: graha,
            engine: .drgganita,
            nirayanaLongitude: nirNow,
            sayanaLongitude: now.sayana,
            meanLongitude: AngleMath.normalize360(now.mean - ayan),
            latitude: now.lat,
            dailyMotion: dailyMotion,
            isRetrograde: dailyMotion < 0,
            angularDiameterArcMin: now.diamArcMin,
            epicycle: nil
        )
    }

    public static func allPositions(julianDay jd: Double, ayanamsaMode: AyanamsaMode) -> [GrahaPosition] {
        Graha.allCases.map { truePosition(for: $0, julianDay: jd, ayanamsaMode: ayanamsaMode) }
    }

    // MARK: - NOAA Refraction-Corrected Sunrise / Sunset

    public static func solarEvents(for date: Date, location: GeoLocation) -> SolarEvents {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = location.timeZone
        let startOfDay = cal.startOfDay(for: date)
        let noonLocal = startOfDay.addingTimeInterval(12.0 * 3600.0)
        let jdNoon = SuryaSiddhantaEngine.julianDay(from: noonLocal)
        let t = julianCenturiesJ2000(jd: jdNoon)

        let earth = earthHeliocentricXYZ(jd: jdNoon)
        let eps = obliquityDeg(jd: jdNoon)
        let decl = AngleMath.asinDeg(AngleMath.sinDeg(eps) * AngleMath.sinDeg(earth.sunLon))

        // Equation of Time (Meeus Ch. 28)
        let y = pow(AngleMath.tanDeg(eps / 2.0), 2)
        let L0rad = earth.sunMean * AngleMath.deg2rad
        let Mrad = AngleMath.normalize360(357.52911 + 35_999.05029 * t) * AngleMath.deg2rad
        let e = 0.016708634 - 0.000042037 * t
        let eotRad = y * sin(2 * L0rad)
            - 2 * e * sin(Mrad)
            + 4 * e * y * sin(Mrad) * cos(2 * L0rad)
            - 0.5 * y * y * sin(4 * L0rad)
            - 1.25 * e * e * sin(2 * Mrad)
        let eotMin = eotRad * AngleMath.rad2deg * 4.0

        // Sunrise/Sunset zenith = 90.833° (includes 34′ refraction + 16′ solar semi-diameter)
        let cosHA = (AngleMath.cosDeg(90.833) / (AngleMath.cosDeg(location.latitude) * AngleMath.cosDeg(decl)))
            - AngleMath.tanDeg(location.latitude) * AngleMath.tanDeg(decl)
        let haDeg = AngleMath.acosDeg(max(-1.0, min(1.0, cosHA)))

        let solarNoonMin = 720.0 - 4.0 * location.longitude - eotMin + location.utcOffsetHours * 60.0
        let sunriseMin = solarNoonMin - haDeg * 4.0
        let sunsetMin = solarNoonMin + haDeg * 4.0

        let solarNoon = startOfDay.addingTimeInterval(solarNoonMin * 60.0)
        let sunrise = startOfDay.addingTimeInterval(sunriseMin * 60.0)
        let sunset = startOfDay.addingTimeInterval(sunsetMin * 60.0)

        let dinamanaHours = (haDeg * 8.0) / 60.0
        let ratrimanaHours = 24.0 - dinamanaHours

        // Current solar altitude & azimuth
        let haNow = date.timeIntervalSince(solarNoon) / 3600.0 * 15.0
        let sinAlt = AngleMath.sinDeg(location.latitude) * AngleMath.sinDeg(decl)
            + AngleMath.cosDeg(location.latitude) * AngleMath.cosDeg(decl) * AngleMath.cosDeg(haNow)
        let alt = AngleMath.asinDeg(sinAlt)
        let az = AngleMath.normalize360(AngleMath.atan2Deg(
            -AngleMath.sinDeg(haNow) * AngleMath.cosDeg(decl),
            AngleMath.cosDeg(location.latitude) * AngleMath.sinDeg(decl)
                - AngleMath.sinDeg(location.latitude) * AngleMath.cosDeg(decl) * AngleMath.cosDeg(haNow)
        ))
        let gnomonRatio: Double? = alt > 0.5 ? (1.0 / AngleMath.tanDeg(alt)) : nil

        return SolarEvents(
            sunrise: sunrise,
            sunset: sunset,
            solarNoon: solarNoon,
            dinamanaHours: dinamanaHours,
            ratrimanaHours: ratrimanaHours,
            dinamanaGhati: VedicTimeConverter.toGhati(hours: dinamanaHours),
            ratrimanaGhati: VedicTimeConverter.toGhati(hours: ratrimanaHours),
            sunDeclinationDeg: decl,
            equationOfTimeMin: eotMin,
            solarAltitudeNowDeg: alt,
            solarAzimuthNowDeg: az,
            gnomonShadowRatio: gnomonRatio
        )
    }
}
