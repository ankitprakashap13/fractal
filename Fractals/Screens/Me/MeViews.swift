import SwiftUI

// MARK: - My star

struct MyStarView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            OrbBackground(variant: 0)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        IconButton(systemName: "gearshape", label: "Settings", size: 40)
                    }
                    VStack(spacing: 8) {
                        ZStack {
                            Circle().fill(FX.gold.opacity(0.35)).frame(width: 150, height: 150).blur(radius: 20)
                            Avatar(color: Sample.me.color, size: 96, ring: true)
                        }
                        Text("Ankit").font(.fx(26, .bold)).foregroundStyle(FX.ink)
                        Text("@ankit · 6 in your sky · 2 constellations").font(.fx(13)).foregroundStyle(FX.muted)
                    }
                    .frame(maxWidth: .infinity)

                    NavigationLink(value: Route.aiLab) {
                        HStack(spacing: 12) {
                            AISpark(size: 44)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Your AI").font(.fx(16, .bold)).foregroundStyle(FX.ink)
                                Text("OpenAI · Assist on · Twin for 2 people").font(.fx(12)).foregroundStyle(FX.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(FX.muted)
                        }
                        .padding(14)
                        .glass(22, tint: FX.peach.opacity(0.16))
                    }
                    .buttonStyle(.plain)

                    SectionLabel(text: "Your posts", trailing: "Dec")
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                        ForEach(Array(([PhotoKind.coffee] + PhotoKind.allCases).enumerated()), id: \.offset) { _, kind in
                            PhotoScene(scene: kind)
                                .aspectRatio(0.8, contentMode: .fit)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(.white, lineWidth: 2))
                        }
                    }

                    Button {
                        model.onboarded = false
                    } label: {
                        Text("Restart the intro").font(.fx(13, .semibold)).foregroundStyle(FX.muted)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)

                    Color.clear.frame(height: 90)
                }
                .screenPadding()
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)
        }
    }
}

// MARK: - AI lab: modes and connection

struct AILabView: View {
    @State private var assist = true
    @State private var twin = true
    @State private var characters = true
    @State private var twinAsks = true

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack { BackButton(); Spacer() }
                    ScreenTitle(eyebrow: "Connected: OpenAI · key on this phone", title: "Your AI")

                    modeCard(icon: "wand.and.stars", color: FX.violet, title: "Assist",
                             detail: "Reply ideas, summaries, post suggestions. Only you see them.", isOn: $assist)
                    VStack(alignment: .leading, spacing: 10) {
                        modeCard(icon: "person.2.wave.2", color: FX.coral, title: "Twin",
                                 detail: "Replies for you to people you choose. Every reply is marked.", isOn: $twin)
                        if twin {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Twin answers").font(.fx(13, .semibold)).foregroundStyle(FX.ink)
                                    Spacer()
                                    AvatarStack(colors: [Sample.mom.color, Sample.rohan.color], size: 24)
                                }
                                HStack {
                                    Text("Ask me before sending").font(.fx(13, .semibold)).foregroundStyle(FX.ink)
                                    Spacer()
                                    FXToggle(isOn: $twinAsks)
                                }
                            }
                            .padding(14)
                            .glass(18, tint: .white.opacity(0.5))
                            .padding(.leading, 20)
                        }
                    }
                    modeCard(icon: "theatermasks", color: FX.teal, title: "Characters",
                             detail: "Chat with AI characters as accounts, like Chef Ravi.", isOn: $characters)

                    NavigationLink(value: Route.chat(Sample.chefRavi)) {
                        HStack(spacing: 12) {
                            Avatar(color: Sample.chefRavi.color, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Chef Ravi").font(.fx(15, .bold)).foregroundStyle(FX.ink)
                                Text("AI character · cooks with what you have").font(.fx(12)).foregroundStyle(FX.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(FX.muted)
                        }
                        .padding(12)
                        .glass(18)
                    }
                    .buttonStyle(.plain)

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "lock.shield.fill").foregroundStyle(FX.green)
                        Text("Your AI runs with your key, from your phone. Messages stay end-to-end encrypted; Fractals never sees them.")
                            .font(.fx(12)).foregroundStyle(FX.muted)
                    }
                    .padding(14)
                    .glass(18, tint: FX.mint.opacity(0.18))
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func modeCard(icon: String, color: Color, title: String, detail: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white).frame(width: 42, height: 42)
                .background(color, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.fx(16, .bold)).foregroundStyle(FX.ink)
                Text(detail).font(.fx(12)).foregroundStyle(FX.muted)
            }
            Spacer()
            FXToggle(isOn: isOn.animation(.snappy))
        }
        .padding(14)
        .glass(22)
    }
}

// MARK: - Ask your AI (sheet)

struct AskView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        AISpark(size: 36)
                        Spacer()
                        IconButton(systemName: "xmark", label: "Close", size: 38) { model.showAsk = false }
                    }
                    Text("What can I do?").font(.fx(28, .bold)).foregroundStyle(FX.ink)

                    VStack(spacing: 8) {
                        ask("What did I miss in Café?", icon: "text.bubble")
                        ask("Plan Meera's birthday surprise", icon: "gift")
                        ask("Which photos from today should I post?", icon: "photo.on.rectangle")
                        ask("Who haven't I talked to in a while?", icon: "person.crop.circle.badge.clock")
                    }

                    NavigationLink(value: Route.askChat) {
                        HStack {
                            Text("Ask anything…").font(.fx(15)).foregroundStyle(FX.muted)
                            Spacer()
                            Image(systemName: "mic.fill").foregroundStyle(FX.violet)
                        }
                        .padding(16)
                        .glass(22, tint: .white.opacity(0.6))
                    }
                    .buttonStyle(.plain)
                }
                .screenPadding()
                .padding(.vertical, 20)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func ask(_ text: String, icon: String) -> some View {
        NavigationLink(value: Route.askChat) {
            HStack(spacing: 12) {
                Image(systemName: icon).foregroundStyle(FX.coral).frame(width: 24)
                Text(text).font(.fx(15, .medium)).foregroundStyle(FX.ink)
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .bold)).foregroundStyle(FX.muted)
            }
            .padding(14)
            .glass(18)
        }
        .buttonStyle(.plain)
    }
}

struct AskChatView: View {
    @State private var draft = ""
    @State private var lines: [ChatMessage] = [
        .init(text: "What did I miss in Café?", mine: true),
        .init(text: "Saturday is on: the space movie at 7, rooftop after. Kabir's bringing the popcorn speech. Nobody has booked tickets yet — want me to remind the group?", mine: false),
    ]

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    BackButton()
                    AISpark(size: 32)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Your AI").font(.fx(16, .bold)).foregroundStyle(FX.ink)
                        Text("Private · only you").font(.fx(11)).foregroundStyle(FX.muted)
                    }
                    Spacer()
                }
                .screenPadding()
                .padding(.vertical, 8)

                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(lines) { m in
                            if m.mine {
                                MessageRow(message: m, color: FX.violet)
                            } else {
                                HStack(alignment: .top, spacing: 8) {
                                    AISpark(size: 22)
                                    Text(m.text).font(.fx(15)).foregroundStyle(FX.ink)
                                    Spacer(minLength: 20)
                                }
                                .padding(12)
                                .glass(20, tint: FX.peach.opacity(0.14))
                            }
                        }
                        HStack(spacing: 8) {
                            NavigationLink(value: Route.groupChat) {
                                Pill(text: "Open Café")
                            }
                            Button {
                                lines.append(.init(text: "Done — I'll nudge Café tomorrow at noon if no one's booked.", mine: false))
                            } label: {
                                Pill(text: "Remind them", on: true)
                            }
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .screenPadding()
                }
                .scrollIndicators(.hidden)

                HStack(spacing: 8) {
                    TextField("Ask your AI", text: $draft)
                        .font(.fx(15))
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .glass(20, tint: .white.opacity(0.6))
                    IconButton(systemName: "arrow.up", label: "Send", style: .ai, size: 40) {
                        let t = draft.trimmingCharacters(in: .whitespaces)
                        guard !t.isEmpty else { return }
                        lines.append(.init(text: t, mine: true))
                        draft = ""
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            lines.append(.init(text: "In sample mode I can't answer yet — connect your key to get real replies.", mine: false))
                        }
                    }
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
        }
    }
}
