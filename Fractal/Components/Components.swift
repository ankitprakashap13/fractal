import SwiftUI

// MARK: - Icon buttons (icons, not word buttons)

enum IconStyle { case glass, primary, soft, ai }

struct IconButton: View {
    var systemName: String
    var label: String
    var style: IconStyle = .glass
    var size: CGFloat = 44
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            IconFace(systemName: systemName, style: style, size: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// The visual part of an icon button, reusable inside NavigationLink.
struct IconFace: View {
    var systemName: String
    var style: IconStyle = .glass
    var size: CGFloat = 44

    var body: some View {
        let icon = Image(systemName: systemName)
            .font(.system(size: size * 0.4, weight: .semibold))
            .frame(width: size, height: size)
        switch style {
        case .primary:
            icon.foregroundStyle(.white)
                .background(FX.violet, in: Circle())
                .shadow(color: FX.violet.opacity(0.4), radius: 9, y: 6)
        case .ai:
            icon.foregroundStyle(.white)
                .background(FX.coral, in: Circle())
                .shadow(color: FX.coral.opacity(0.4), radius: 9, y: 6)
        case .soft:
            icon.foregroundStyle(FX.ink)
                .background(FX.ink.opacity(0.07), in: Circle())
        case .glass:
            icon.foregroundStyle(FX.ink)
                .glass(size / 2)
        }
    }
}

struct BackButton: View {
    @Environment(\.dismiss) private var dismiss
    var label = "Back"
    var systemName = "chevron.left"

    var body: some View {
        IconButton(systemName: systemName, label: label, size: 40) { dismiss() }
    }
}

// MARK: - AI tag (coral sparkle = your AI)

struct AISpark: View {
    var size: CGFloat = 16
    var body: some View {
        Image(systemName: "sparkle")
            .font(.system(size: size * 0.55, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(FX.coral, in: Circle())
    }
}

struct AITag: View {
    var text: String
    var font: Font = .fx(11, .semibold)

    var body: some View {
        HStack(spacing: 5) {
            AISpark(size: 16)
            Text(text).font(font).foregroundStyle(FX.ink).lineLimit(1)
        }
        .padding(.leading, 3)
        .padding(.trailing, 9)
        .padding(.vertical, 3)
        .glassCapsule(tint: .white.opacity(0.7))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Your AI: \(text)")
    }
}

struct AILabel: View {
    var text: String
    var body: some View {
        HStack(spacing: 6) {
            AISpark(size: 20)
            Text(text.uppercased()).font(.fx(11, .bold)).kerning(0.4).foregroundStyle(FX.aiText)
        }
    }
}

// MARK: - People

struct Avatar: View {
    var color: Color
    var size: CGFloat = 36
    var ring: Bool = false
    var dashed: Bool = false

    var body: some View {
        Circle()
            .fill(dashed ? Color(hex: 0xE1DEEB) : color)
            .frame(width: size, height: size)
            .overlay {
                if dashed {
                    Circle().strokeBorder(Color(hex: 0xA9A6BC), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                } else {
                    Circle().strokeBorder(.white, lineWidth: 2)
                }
            }
            .padding(ring ? 3 : 0)
            .overlay {
                if ring { Circle().stroke(FX.violet, lineWidth: 2) }
            }
    }
}

struct AvatarStack: View {
    var colors: [Color]
    var size: CGFloat = 28
    var extra: Int = 0

    var body: some View {
        HStack(spacing: -size * 0.33) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, c in
                Avatar(color: c, size: size)
            }
            if extra > 0 {
                Text("+\(extra)")
                    .font(.fx(10, .bold)).foregroundStyle(.white)
                    .frame(width: size, height: size)
                    .background(FX.ink, in: Circle())
                    .overlay(Circle().strokeBorder(.white, lineWidth: 2))
            }
        }
    }
}

// MARK: - Chips, badges, toggles

struct Pill: View {
    var text: String
    var on: Bool = false

    var body: some View {
        Text(text)
            .font(.fx(13, .semibold))
            .foregroundStyle(on ? .white : FX.ink)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background {
                if on { Capsule().fill(FX.violet) }
            }
            .modifier(OptionalGlassCapsule(enabled: !on))
    }
}

private struct OptionalGlassCapsule: ViewModifier {
    var enabled: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if enabled { content.glassCapsule() } else { content }
    }
}

struct CountBadge: View {
    var count: Int
    var color: Color = FX.violet
    var body: some View {
        Text("\(count)")
            .font(.fx(11, .heavy)).foregroundStyle(.white)
            .padding(.horizontal, 6).frame(minWidth: 20, minHeight: 20)
            .background(color, in: Capsule())
    }
}

struct FXToggle: View {
    @Binding var isOn: Bool
    var body: some View {
        Toggle("", isOn: $isOn).labelsHidden().tint(FX.violet)
    }
}

struct ReasonTag: View {
    var text: String
    var color: Color
    var body: some View {
        Text(text)
            .font(.fx(10, .bold)).foregroundStyle(color)
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background(color.opacity(0.12), in: Capsule())
    }
}

struct PageDots: View {
    var count: Int
    var index: Int
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == index ? FX.violet : FX.ink.opacity(0.2))
                    .frame(width: i == index ? 18 : 6, height: 6)
            }
        }
        .animation(.snappy, value: index)
    }
}

struct DateTile: View {
    var month: String
    var day: String
    var color: Color
    var size: CGFloat = 44

    var body: some View {
        VStack(spacing: 0) {
            Text(month).font(.fx(9, .heavy)).foregroundStyle(color)
            Text(day).font(.fx(16, .heavy)).foregroundStyle(FX.ink)
        }
        .frame(width: size, height: size)
        .background(.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct Handwritten: View {
    var text: String
    var size: CGFloat = 20
    var color: Color = Color(hex: 0x5A4300)
    var body: some View {
        Text(text)
            .font(.custom("Noteworthy-Bold", size: size))
            .foregroundStyle(color)
    }
}
