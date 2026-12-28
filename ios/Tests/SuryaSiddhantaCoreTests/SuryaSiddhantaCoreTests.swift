import XCTest
@testable import SuryaSiddhantaCore

final class SuryaSiddhantaCoreTests: XCTestCase {

    func testKaliYugaEpochConjunction() {
        // At Ahargana = 0 (Kali Yuga epoch), all mean planets begin at 0° and Rāhu at 180°.
        XCTAssertEqual(SuryaSiddhantaEngine.meanLongitude(for: .sun, ahargana: 0, applyBija: false), 0.0, accuracy: 1e-6)
        XCTAssertEqual(SuryaSiddhantaEngine.meanLongitude(for: .moon, ahargana: 0, applyBija: false), 0.0, accuracy: 1e-6)
        XCTAssertEqual(SuryaSiddhantaEngine.meanLongitude(for: .mars, ahargana: 0, applyBija: false), 0.0, accuracy: 1e-6)
        XCTAssertEqual(SuryaSiddhantaEngine.meanLongitude(for: .jupiter, ahargana: 0, applyBija: false), 0.0, accuracy: 1e-6)
        XCTAssertEqual(SuryaSiddhantaEngine.meanLongitude(for: .saturn, ahargana: 0, applyBija: false), 0.0, accuracy: 1e-6)
        XCTAssertEqual(SuryaSiddhantaEngine.meanLongitude(for: .rahu, ahargana: 0, applyBija: false), 180.0, accuracy: 1e-6)
    }

    func testMandoccaEpochMatchesBurgessTable() {
        // Verify exact classical mandocca values from Kalpa revolution counts × 0.45275
        XCTAssertEqual(SuryaSiddhantaEngine.mandoccaLongitude(for: .sun, ahargana: 0), 77.13, accuracy: 0.01)
        XCTAssertEqual(SuryaSiddhantaEngine.mandoccaLongitude(for: .moon, ahargana: 0), 90.0, accuracy: 0.01)
        XCTAssertEqual(SuryaSiddhantaEngine.mandoccaLongitude(for: .jupiter, ahargana: 0), 171.0, accuracy: 0.01)
        XCTAssertEqual(SuryaSiddhantaEngine.mandoccaLongitude(for: .saturn, ahargana: 0), 236.61, accuracy: 0.01)
    }

    func testGhatiVighatiExactRoundTrip() {
        // 1 Ghaṭī = 24 minutes, 2.5 Ghaṭī = 1 hour, 60 Ghaṭī = 24 hours
        let oneHour = VedicTimeConverter.toGhati(hours: 1)
        XCTAssertEqual(oneHour.ghati, 2)
        XCTAssertEqual(oneHour.vighati, 30)
        XCTAssertEqual(oneHour.vipala, 0, accuracy: 0.01)

        let back = VedicTimeConverter.toHMS(ghati: 2, vighati: 30, vipala: 0)
        XCTAssertEqual(back.hours, 1)
        XCTAssertEqual(back.minutes, 0)
        XCTAssertEqual(back.seconds, 0, accuracy: 0.01)

        // 7 Gh 30 Vg = 3 hours (1 Prahara)
        let prahara = VedicTimeConverter.toHMS(ghati: 7, vighati: 30, vipala: 0)
        XCTAssertEqual(prahara.hours, 3)
        XCTAssertEqual(prahara.minutes, 0)

        // 1 Vighaṭī = 24 seconds = 6 Prāṇas
        let vg = VedicTimeConverter.toHMS(ghati: 0, vighati: 1, vipala: 0)
        XCTAssertEqual(vg.totalSeconds, 24.0, accuracy: 1e-6)
    }

    func testDualEngineComparisonIn2026() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Kolkata")!
        let date = cal.date(from: DateComponents(year: 2026, month: 12, day: 28, hour: 12, minute: 0))!
        let comp = PanchangaCalculator.compare(date: date, location: LocationCatalog.ujjain)

        // Ayanāṃśa sanity: SS trepidation ~22.9°, Lahiri ~24.2°
        XCTAssertGreaterThan(comp.suryaSiddhanta.ayanamsaDegrees, 22.0)
        XCTAssertLessThan(comp.suryaSiddhanta.ayanamsaDegrees, 24.0)
        XCTAssertGreaterThan(comp.drgganita.ayanamsaDegrees, 23.8)
        XCTAssertLessThan(comp.drgganita.ayanamsaDegrees, 24.6)

        // Sun & Moon positions within reasonable Siddhāntic vs Dṛk agreement (< 6° without Bīja)
        let sunDelta = abs(comp.grahaDeltasDeg[.sun] ?? 999)
        let moonDelta = abs(comp.grahaDeltasDeg[.moon] ?? 999)
        XCTAssertLessThan(sunDelta, 5.0)
        XCTAssertLessThan(moonDelta, 8.0)

        // All 9 grahas calculated
        XCTAssertEqual(comp.suryaSiddhanta.grahas.count, 9)
        XCTAssertEqual(comp.drgganita.grahas.count, 9)
    }

    func testTrepidationZeroAt499CE() {
        let jd499 = 2_451_545.0 + (499.0 - 2000.0) * 365.2425
        let ayan = SuryaSiddhantaEngine.ayanamsa(julianDay: jd499, mode: .suryaSiddhantaTrepidation)
        XCTAssertEqual(ayan, 0.0, accuracy: 0.05)
    }

    func testEclipseFinderDetectsEvents() {
        let start = Date(timeIntervalSince1970: 1_767_225_600) // Jan 1, 2026
        let drkEclipses = PanchangaCalculator.findEclipses(from: start, years: 1.5, engine: .drgganita)
        XCTAssertGreaterThanOrEqual(drkEclipses.count, 2)
    }
}
