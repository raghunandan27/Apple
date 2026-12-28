# Sūrya Siddhānta + Dṛggaṇita (Native iOS 17+ SwiftUI App)

An advanced, zero-dependency native **SwiftUI (iOS 17+)** astronomical application supporting seamless live switching between:

1. **Traditional *Sūrya Siddhānta*** (verbatim Mahāyuga constants from Burgess 1860, pulsating odd/even Manda & Śīghra epicycles, Ch. II v.43–45 four-step iterative Tārāgraha correction, optional Bīja saṃskāra & 24-entry `Ardha-Jyā` sine table, Ch. III ±27° trepidation Ayanāṃśa, and *Cara* sunrise/sunset).
2. **Modern Observational *Dṛggaṇita (Dṛk)*** (J2000.0 Keplerian orbital elements, Meeus/ELP-2000 truncated lunar series, Lahiri/Chitrapakṣa, Revatī Pakṣa, B.V. Raman, KP Ayanāṃśa, and NOAA refraction-corrected sunrise/sunset).
3. **Side-by-Side Comparison (`Compare`)** showing exact Δ deltas on Tithi end-times, Ayanāṃśa, Sunrise, and every Navagraha longitude.
4. **Bidirectional *Ghaṭī–Vighaṭī–Vipala ↔ Hours–Minutes–Seconds* Converter** supporting both pure duration mode and *Sūryodaya*-anchored *Iṣṭakāla* mode.

## Building on macOS / Xcode

```bash
cd ios
brew install xcodegen   # once
xcodegen generate       # creates SuryaSiddhanta.xcodeproj
open SuryaSiddhanta.xcodeproj
```

Or run the pure Swift astronomy core tests anywhere Swift 5.9+ is installed:

```bash
cd ios
swift test
```

## Architecture

- `Sources/SuryaSiddhantaCore/` — Pure Swift astronomical core (zero UIKit dependency)
- `Sources/SuryaSiddhantaApp/` — Native SwiftUI views with `@Observable` state & dual themes (**Obsidian Observatory** & **Temple Parchment**)
- `Widgets/` — Home Screen / Lock Screen WidgetKit extension
- `Tests/SuryaSiddhantaCoreTests/` — XCTest suite validating Kali Yuga epoch, mandoccas, Ghaṭī round-trips, SS vs Dṛk comparison, and eclipse detection
