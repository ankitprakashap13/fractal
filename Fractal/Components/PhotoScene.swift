import SwiftUI

/// Drawn stand-ins for camera-roll photos and videos (sample data, no real images).
enum PhotoKind: String, CaseIterable, Hashable {
    case sunset, park, city, dog, coffee, beach, villa
}

struct PhotoScene: View {
    var scene: PhotoKind

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack(alignment: .topLeading) {
                switch scene {
                case .sunset:
                    Color(hex: 0xFF6B3D)
                    Circle().fill(Color(hex: 0xFFD23F)).frame(width: w * 0.34, height: w * 0.34)
                        .offset(x: w * 0.33, y: h * 0.2)
                    Rectangle().fill(Color(hex: 0x4B2FA8)).frame(height: h * 0.4).offset(y: h * 0.6)
                    Rectangle().fill(Color(hex: 0xFF9F5A)).frame(height: max(2, h * 0.02)).offset(y: h * 0.6)
                case .park:
                    Color(hex: 0x5FD39A)
                    Capsule().fill(Color(hex: 0x1E9E5F)).frame(width: w * 0.3, height: h * 1.1).offset(x: w * 0.12, y: h * 0.45)
                    Capsule().fill(Color(hex: 0x137A48)).frame(width: w * 0.38, height: h * 1.4).offset(x: w * 0.48, y: h * 0.3)
                case .city:
                    Color(hex: 0xFFB36B)
                    Rectangle().fill(Color(hex: 0x2D2A8C)).frame(height: h * 0.38).offset(y: h * 0.62)
                    Rectangle().fill(Color(hex: 0x2D2A8C)).frame(width: w * 0.14, height: h * 0.22).offset(x: w * 0.14, y: h * 0.4)
                    Rectangle().fill(Color(hex: 0x2D2A8C)).frame(width: w * 0.18, height: h * 0.3).offset(x: w * 0.58, y: h * 0.32)
                case .dog:
                    Color(hex: 0xFF8CCB)
                    Ellipse().fill(Color(hex: 0x9C6338)).frame(width: w * 0.18, height: h * 0.24).offset(x: w * 0.22, y: h * 0.24)
                    Ellipse().fill(Color(hex: 0x9C6338)).frame(width: w * 0.18, height: h * 0.24).offset(x: w * 0.6, y: h * 0.24)
                    Ellipse().fill(Color(hex: 0xC27840)).frame(width: w * 0.5, height: h * 0.46).offset(x: w * 0.25, y: h * 0.3)
                case .coffee:
                    Color(hex: 0xF2C590)
                    Circle().fill(.white).frame(width: w * 0.4, height: w * 0.4).offset(x: w * 0.3, y: h * 0.3)
                    Circle().fill(Color(hex: 0x7A4A2A)).frame(width: w * 0.26, height: w * 0.26).offset(x: w * 0.37, y: h * 0.37)
                case .beach:
                    Color(hex: 0x4FC3FF)
                    Circle().fill(Color(hex: 0xFFD23F)).frame(width: w * 0.22, height: w * 0.22).offset(x: w * 0.6, y: h * 0.16)
                    Rectangle().fill(Color(hex: 0xF2C590)).frame(height: h * 0.28).offset(y: h * 0.72)
                case .villa:
                    Color(hex: 0x5FD39A)
                    Rectangle().fill(.white).frame(width: w * 0.44, height: h * 0.46).offset(x: w * 0.18, y: h * 0.54)
                    Triangle().fill(Color(hex: 0xFF6B3D)).frame(width: w * 0.56, height: h * 0.22).offset(x: w * 0.12, y: h * 0.32)
                    Rectangle().fill(Color(hex: 0x4FC3FF)).frame(width: w * 0.34, height: h * 0.18).offset(x: w * 0.66, y: h * 0.82)
                }
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
        }
        .accessibilityHidden(true)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// A photo laid down like a print: white border, rounded, soft shadow, optional tilt.
struct PhotoPrint: View {
    var scene: PhotoKind
    var width: CGFloat
    var height: CGFloat
    var tilt: Double = 0
    var radius: CGFloat = 20
    var border: CGFloat = 3
    var circle: Bool = false

    var body: some View {
        PhotoScene(scene: scene)
            .frame(width: width, height: height)
            .clipShape(circle ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous)))
            .overlay {
                if circle {
                    Circle().strokeBorder(.white, lineWidth: border)
                } else {
                    RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(.white, lineWidth: border)
                }
            }
            .shadow(color: FX.ink.opacity(0.16), radius: 13, y: 12)
            .rotationEffect(.degrees(tilt))
    }
}

struct Thumb: View {
    var scene: PhotoKind
    var size: CGFloat = 40
    var radius: CGFloat = 10
    var body: some View {
        PhotoScene(scene: scene)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(.white, lineWidth: 2))
    }
}
