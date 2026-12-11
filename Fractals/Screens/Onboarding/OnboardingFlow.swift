import SwiftUI

struct OnboardingFlow: View {
    @State private var step = 0

    var body: some View {
        ZStack {
            if step == 0 {
                WelcomeView { withAnimation(.snappy) { step = 1 } }
                    .transition(.move(edge: .leading).combined(with: .opacity))
            } else {
                ConnectAIView { withAnimation(.snappy) { step = 0 } }
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
    }
}

// MARK: - Welcome

struct WelcomeView: View {
    var onNext: () -> Void

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: 20)
                ZStack {
                    PhotoPrint(scene: .sunset, width: 150, height: 190, tilt: -8)
                        .offset(x: -70, y: 0)
                    PhotoPrint(scene: .dog, width: 140, height: 170, tilt: 7)
                        .offset(x: 80, y: 30)
                    PhotoPrint(scene: .park, width: 96, height: 96, tilt: 0, circle: true)
                        .offset(x: 10, y: -110)
                    AITag(text: "Warmest light. Lead with this.")
                        .offset(x: -10, y: 130)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 340)

                Spacer(minLength: 20)

                Text("Fractals").font(.fx(15, .bold)).foregroundStyle(FX.violet)
                Text("Your day, your people,\nyour own AI.")
                    .font(.fx(32, .bold)).foregroundStyle(FX.ink)
                    .padding(.top, 6)
                Text("Bring the AI you already use. It helps you post, plan and keep up — and never posts without your tap.")
                    .font(.fx(15)).foregroundStyle(FX.muted)
                    .padding(.top, 10)

                HStack {
                    PageDots(count: 2, index: 0)
                    Spacer()
                    IconButton(systemName: "arrow.right", label: "Continue", style: .primary, size: 58, action: onNext)
                }
                .padding(.top, 28)
                .padding(.bottom, 12)
            }
            .screenPadding()
        }
    }
}

// MARK: - Connect your AI

struct ConnectAIView: View {
    @Environment(AppModel.self) private var model
    var onBack: () -> Void

    enum Provider: String, CaseIterable, Identifiable {
        case openai = "OpenAI"
        case anthropic = "Claude (API key)"
        case gemini = "Gemini"
        case openrouter = "OpenRouter"
        case onDevice = "On this phone"
        var id: String { rawValue }

        var color: Color {
            switch self {
            case .openai: return FX.teal
            case .anthropic: return FX.orange
            case .gemini: return FX.blue
            case .openrouter: return FX.violet
            case .onDevice: return FX.ink
            }
        }

        var symbol: String {
            switch self {
            case .onDevice: return "iphone"
            default: return "key.fill"
            }
        }
    }

    @State private var provider: Provider = .openai
    @State private var key = ""

    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        IconButton(systemName: "chevron.left", label: "Back", size: 40, action: onBack)
                        Spacer()
                        PageDots(count: 2, index: 1)
                    }
                    ScreenTitle(eyebrow: "Step 2 of 2", title: "Connect your AI")
                    Text("Paste a key or use a model on your phone. Sign-in with your AI account comes later.")
                        .font(.fx(15)).foregroundStyle(FX.muted)

                    VStack(spacing: 8) {
                        ForEach(Provider.allCases) { p in
                            Button { provider = p } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: p.symbol)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 36, height: 36)
                                        .background(p.color, in: Circle())
                                    Text(p.rawValue).font(.fx(16, .semibold)).foregroundStyle(FX.ink)
                                    Spacer()
                                    Image(systemName: provider == p ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 22))
                                        .foregroundStyle(provider == p ? FX.violet : FX.ink.opacity(0.25))
                                }
                                .padding(12)
                                .glass(18, tint: .white.opacity(provider == p ? 0.7 : 0.35))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if provider != .onDevice {
                        HStack(spacing: 10) {
                            Image(systemName: "key").foregroundStyle(FX.muted)
                            SecureField("Paste your \(provider.rawValue) key", text: $key)
                                .font(.fx(15))
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        .padding(14)
                        .glass(16, tint: .white.opacity(0.6))
                    }

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "lock.fill").foregroundStyle(FX.green)
                        Text("Your key stays in this phone's Keychain. Chats are end-to-end encrypted. Nothing uploads until you tap post.")
                            .font(.fx(13)).foregroundStyle(FX.muted)
                    }
                    .padding(14)
                    .glass(16, tint: FX.mint.opacity(0.18))

                    HStack {
                        Text("Sample mode — any key works")
                            .font(.fx(12, .medium)).foregroundStyle(FX.muted)
                        Spacer()
                        IconButton(systemName: "checkmark", label: "Connect and start", style: .primary, size: 58) {
                            model.onboarded = true
                        }
                    }
                    .padding(.top, 6)
                }
                .screenPadding()
                .padding(.vertical, 12)
            }
            .scrollIndicators(.hidden)
        }
    }
}
