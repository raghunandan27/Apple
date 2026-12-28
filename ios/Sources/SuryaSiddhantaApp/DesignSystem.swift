import SwiftUI
import SuryaSiddhantaCore

/// Switchable luxury visual themes:
/// - **Obsidian Observatory**: Deep cosmic midnight with burnished temple gold & saffron accents.
/// - **Temple Parchment**: Warm palm-leaf manuscript with bronze, vermilion, and deep indigo ink.
enum AppTheme: String, CaseIterable, Identifiable {
    case observatory
    case parchment

    var id: String { rawValue }
    var title: String { self == .observatory ? "Observatory" : "Parchment" }
    var icon: String { self == .observatory ? "moon.stars.fill" : "sun.max.fill" }
}

struct ThemePalette {
    let background: Color
    let surface: Color
    let surfaceElevated: Color
    let border: Color
    let textPrimary: Color
    let textSecondary: Color
    let accentGold: Color
    let accentSaffron: Color
    let accentDrk: Color      // Cool cyan/cerulean accent distinguishing Dṛggaṇita
    let accentAlert: Color
    let accentGood: Color
    let isDark: Bool

    static func forTheme(_ theme: AppTheme) -> ThemePalette {
        switch theme {
        case .observatory:
            return ThemePalette(
                background: Color(red: 0.04, green: 0.05, blue: 0.09),
                surface: Color(red: 0.08, green: 0.10, blue: 0.16),
                surfaceElevated: Color(red: 0.11, green: 0.14, blue: 0.22),
                border: Color(red: 0.88, green: 0.72, blue: 0.36).opacity(0.22),
                textPrimary: Color(red: 0.96, green: 0.94, blue: 0.89),
                textSecondary: Color(red: 0.67, green: 0.71, blue: 0.79),
                accentGold: Color(red: 0.92, green: 0.73, blue: 0.33),
                accentSaffron: Color(red: 0.96, green: 0.51, blue: 0.22),
                accentDrk: Color(red: 0.31, green: 0.79, blue: 0.94),
                accentAlert: Color(red: 0.93, green: 0.38, blue: 0.36),
                accentGood: Color(red: 0.32, green: 0.82, blue: 0.62),
                isDark: true
            )
        case .parchment:
            return ThemePalette(
                background: Color(red: 0.96, green: 0.93, blue: 0.86),
                surface: Color(red: 0.99, green: 0.97, blue: 0.92),
                surfaceElevated: Color(red: 0.93, green: 0.89, blue: 0.79),
                border: Color(red: 0.52, green: 0.36, blue: 0.16).opacity(0.24),
                textPrimary: Color(red: 0.16, green: 0.12, blue: 0.08),
                textSecondary: Color(red: 0.42, green: 0.34, blue: 0.24),
                accentGold: Color(red: 0.66, green: 0.44, blue: 0.10),
                accentSaffron: Color(red: 0.76, green: 0.29, blue: 0.10),
                accentDrk: Color(red: 0.09, green: 0.43, blue: 0.62),
                accentAlert: Color(red: 0.72, green: 0.17, blue: 0.16),
                accentGood: Color(red: 0.11, green: 0.50, blue: 0.34),
                isDark: false
            )
        }
    }

    func engineColor(_ engine: CalculationEngine) -> Color {
        switch engine {
        case .suryaSiddhanta: return accentSaffron
        case .drgganita: return accentDrk
        case .compare: return accentGold
        }
    }
}

struct AstrolabeCardModifier: ViewModifier {
    let palette: ThemePalette
    var cornerRadius: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(palette.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(palette.border, lineWidth: 1)
                    )
            )
    }
}

extension View {
    func astrolabeCard(palette: ThemePalette, cornerRadius: CGFloat = 18) -> some View {
        modifier(AstrolabeCardModifier(palette: palette, cornerRadius: cornerRadius))
    }
}

/// Persistent animated segmented control to switch between Sūrya Siddhānta, Dṛggaṇita, and Compare.
struct EngineSwitcherPill: View {
    @Binding var selection: CalculationEngine
    let palette: ThemePalette
    let showSanskrit: Bool
    @Namespace private var pillNS

    var body: some View {
        HStack(spacing: 4) {
            ForEach(CalculationEngine.allCases) { mode in
                let isSelected = selection == mode
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        selection = mode
                    }
                } label: {
                    VStack(spacing: 1) {
                        Text(mode == .suryaSiddhanta ? "Sūrya" : (mode == .drgganita ? "Dṛk" : "Compare"))
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                        if showSanskrit {
                            Text(mode == .suryaSiddhanta ? "सिद्धान्त" : (mode == .drgganita ? "दृग्गणित" : "तुलना"))
                                .font(.system(size: 9))
                                .opacity(0.85)
                        }
                    }
                    .foregroundStyle(isSelected ? (palette.isDark ? Color.black : Color.white) : palette.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(palette.engineColor(mode))
                                .matchedGeometryEffect(id: "engine-pill", in: pillNS)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(
            Capsule()
                .fill(palette.surfaceElevated)
                .overlay(Capsule().strokeBorder(palette.border, lineWidth: 1))
        )
    }
}
