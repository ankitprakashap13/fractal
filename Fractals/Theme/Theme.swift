import SwiftUI

/// Fractals design tokens: layered glass on a soft lilac ground.
/// Violet = your actions. Coral = anything your AI wrote or suggests.
enum FX {
    static let ink = Color(hex: 0x1C1B29)
    static let muted = Color(hex: 0x5E5B73)
    static let ground = Color(hex: 0xF6F1FF)
    static let violet = Color(hex: 0x6A4BFF)
    static let coral = Color(hex: 0xFF7A59)
    static let aiText = Color(hex: 0xC2410C)
    static let green = Color(hex: 0x1E9E5F)
    static let live = Color(hex: 0xFF3B5C)

    // Glow and tint colours
    static let peach = Color(hex: 0xFFA98A)
    static let lilac = Color(hex: 0xB3A4FF)
    static let mint = Color(hex: 0x86E3BE)

    // Star colours
    static let pink = Color(hex: 0xFF4FA8)
    static let blue = Color(hex: 0x4D8DFF)
    static let gold = Color(hex: 0xFFB300)
    static let orange = Color(hex: 0xFF8A3D)
    static let teal = Color(hex: 0x24C98A)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension Font {
    /// One calm, rounded family across the app.
    static func fx(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - Glass

struct GlassBackground: ViewModifier {
    var radius: CGFloat
    var tint: Color
    var stroke: Color

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(tint)
                }
            }
            .overlay(shape.stroke(stroke, lineWidth: 1))
            .shadow(color: FX.ink.opacity(0.08), radius: 15, x: 0, y: 8)
    }
}

extension View {
    /// Frosted, see-through card.
    func glass(_ radius: CGFloat = 22, tint: Color = .white.opacity(0.35), stroke: Color = .white.opacity(0.75)) -> some View {
        modifier(GlassBackground(radius: radius, tint: tint, stroke: stroke))
    }

    /// Frosted capsule, for chips and tags.
    func glassCapsule(tint: Color = .white.opacity(0.45)) -> some View {
        modifier(GlassBackground(radius: 999, tint: tint, stroke: .white.opacity(0.75)))
    }
}

// MARK: - Background glows

struct OrbBackground: View {
    var variant: Int = 0

    private var colors: [Color] {
        switch variant % 3 {
        case 1: return [FX.lilac, FX.peach, FX.mint]
        case 2: return [FX.mint, FX.lilac, FX.peach]
        default: return [FX.peach, FX.lilac, FX.mint]
        }
    }

    var body: some View {
        ZStack {
            FX.ground
            Circle().fill(colors[0]).frame(width: 260, height: 260).blur(radius: 46).offset(x: -130, y: -170)
            Circle().fill(colors[1]).frame(width: 280, height: 280).blur(radius: 46).offset(x: 130, y: 20)
            Circle().fill(colors[2]).frame(width: 250, height: 240).blur(radius: 46).offset(x: -120, y: 290)
        }
        .opacity(0.95)
        .ignoresSafeArea()
    }
}

// MARK: - Common layout helpers

extension View {
    /// Screen padding used everywhere.
    func screenPadding() -> some View { padding(.horizontal, 20) }
}

struct ScreenTitle: View {
    var eyebrow: String? = nil
    var title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let eyebrow {
                Text(eyebrow).font(.fx(13, .medium)).foregroundStyle(FX.muted)
            }
            Text(title).font(.fx(28, .bold)).foregroundStyle(FX.ink)
        }
    }
}

struct SectionLabel: View {
    var text: String
    var trailing: String? = nil

    var body: some View {
        HStack {
            Text(text).font(.fx(13, .bold)).foregroundStyle(FX.ink)
            Spacer()
            if let trailing {
                Text(trailing).font(.fx(12, .semibold)).foregroundStyle(FX.muted)
            }
        }
    }
}
