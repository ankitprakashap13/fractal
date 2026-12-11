import SwiftUI

// MARK: - Group chat (Café)

struct GroupChatView: View {
    @State private var draft = ""

    private struct Line: Identifiable {
        let id = UUID()
        let person: Person
        let text: String
        var photo: PhotoKind? = nil
        var poll: Bool = false
    }

    private let lines: [Line] = [
        .init(person: Sample.kabir, text: "Who's in for Saturday?"),
        .init(person: Sample.meera, text: "Me!! Movie then food?"),
        .init(person: Sample.rohan, text: "", photo: .city),
        .init(person: Sample.rohan, text: "This rooftop place after, 10 min from PVR"),
        .init(person: Sample.aisha, text: "Vote for the movie", poll: true),
        .init(person: Sample.meera, text: "Kabir's popcorn speech last time was legendary 😂"),
        .init(person: Sample.kabir, text: "It's an art form"),
    ]

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    BackButton()
                    Avatar(color: FX.peach, size: 38)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Café").font(.fx(16, .bold)).foregroundStyle(FX.ink)
                        Text("5 people · E2E encrypted").font(.fx(11)).foregroundStyle(FX.green)
                    }
                    Spacer()
                    NavigationLink(value: Route.conclusion) {
                        HStack(spacing: 5) {
                            AISpark(size: 18)
                            Text("Wrap up").font(.fx(13, .bold)).foregroundStyle(FX.aiText)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 8)
                        .glassCapsule(tint: FX.peach.opacity(0.25))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Wrap up this chat")
                }
                .screenPadding()
                .padding(.vertical, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(lines) { line in
                            HStack(alignment: .top, spacing: 8) {
                                Avatar(color: line.person.color, size: 28)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(line.person.name).font(.fx(11, .bold)).foregroundStyle(FX.muted)
                                    if let photo = line.photo {
                                        PhotoPrint(scene: photo, width: 190, height: 130, tilt: -2, radius: 16)
                                    } else if line.poll {
                                        poll
                                    } else {
                                        Text(line.text).font(.fx(15)).foregroundStyle(FX.ink)
                                            .padding(.horizontal, 12).padding(.vertical, 9)
                                            .glass(18, tint: .white.opacity(0.6))
                                    }
                                }
                                Spacer(minLength: 30)
                            }
                        }
                    }
                    .screenPadding()
                    .padding(.vertical, 8)
                }
                .scrollIndicators(.hidden)

                HStack(spacing: 8) {
                    IconButton(systemName: "plus", label: "Attach", size: 40)
                    TextField("Message Café", text: $draft)
                        .font(.fx(15))
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .glass(20, tint: .white.opacity(0.6))
                    IconButton(systemName: "arrow.up", label: "Send", style: .primary, size: 40) { draft = "" }
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
        }
    }

    private var poll: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Which movie Saturday?").font(.fx(14, .bold)).foregroundStyle(FX.ink)
            pollRow("The space one", 3, of: 5)
            pollRow("The heist comedy", 2, of: 5)
        }
        .padding(12)
        .frame(width: 230)
        .glass(18, tint: .white.opacity(0.6))
    }

    private func pollRow(_ title: String, _ votes: Int, of total: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.fx(13, .medium)).foregroundStyle(FX.ink)
                Spacer()
                Text("\(votes)").font(.fx(12, .bold)).foregroundStyle(FX.violet)
            }
            GeometryReader { geo in
                Capsule().fill(FX.violet.opacity(0.12))
                    .overlay(alignment: .leading) {
                        Capsule().fill(FX.violet).frame(width: geo.size.width * CGFloat(votes) / CGFloat(total))
                    }
            }
            .frame(height: 6)
        }
    }
}

// MARK: - Conclusion: what the group decided

struct ConclusionView: View {
    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack { BackButton(); Spacer() }
                    AILabel(text: "Wrap-up of 46 messages")
                    Text("Saturday is on").font(.fx(28, .bold)).foregroundStyle(FX.ink)

                    VStack(alignment: .leading, spacing: 12) {
                        decision(icon: "film", color: FX.orange, title: "The space one, 7 pm", detail: "3 of 5 voted · PVR Forum")
                        decision(icon: "fork.knife", color: FX.pink, title: "Rooftop after", detail: "Rohan's pick, 10 min away")
                        decision(icon: "person.3.fill", color: FX.violet, title: "5 going", detail: "Kabir brings the popcorn speech")
                    }
                    .padding(16)
                    .glass(24, tint: .white.opacity(0.5))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Still open").font(.fx(13, .bold)).foregroundStyle(FX.ink)
                        HStack(spacing: 8) {
                            Image(systemName: "questionmark.circle").foregroundStyle(FX.muted)
                            Text("Who books the tickets?").font(.fx(14)).foregroundStyle(FX.ink)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glass(20)

                    Text("Everyone sees this once you agree. Then turn the best bits into a post.")
                        .font(.fx(12)).foregroundStyle(FX.muted)

                    HStack(spacing: 12) {
                        IconButton(systemName: "pencil", label: "Edit wrap-up", size: 52)
                        Spacer()
                        NavigationLink(value: Route.groupPost) {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark").font(.system(size: 16, weight: .bold))
                                Text("Agree & make a post").font(.fx(15, .bold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18).padding(.vertical, 16)
                            .background(FX.violet, in: Capsule())
                            .shadow(color: FX.violet.opacity(0.4), radius: 9, y: 6)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func decision(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white).frame(width: 38, height: 38)
                .background(color, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.fx(16, .bold)).foregroundStyle(FX.ink)
                Text(detail).font(.fx(12)).foregroundStyle(FX.muted)
            }
            Spacer()
        }
    }
}

// MARK: - Post the best bits of a group chat

struct GroupPostView: View {
    @Environment(\.dismiss) private var dismiss

    private struct Pick: Identifiable, Equatable {
        let id: String
        var kind: String
        var text: String
        var scene: PhotoKind?
        var who: Person
    }

    @State private var picks: [Pick] = [
        .init(id: "a", kind: "Photo", text: "Rooftop view", scene: .city, who: Sample.rohan),
        .init(id: "b", kind: "Quote", text: "\u{201C}It's an art form\u{201D}", scene: nil, who: Sample.kabir),
        .init(id: "c", kind: "Poll", text: "The space one won 3–2", scene: nil, who: Sample.aisha),
        .init(id: "d", kind: "Quote", text: "\u{201C}popcorn speech was legendary\u{201D}", scene: nil, who: Sample.meera),
    ]
    @State private var format = 0
    @State private var done = false

    private let formats: [(String, String, String)] = [
        ("rectangle.stack", "Recap", "Photo + 2 best lines"),
        ("film", "Reel", "Photos, poll result, music"),
        ("quote.bubble", "Quote card", "Kabir's line, big"),
    ]

    var body: some View {
        ZStack {
            OrbBackground(variant: 0)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack { BackButton(); Spacer() }
                    ScreenTitle(eyebrow: "From Café", title: "Post the best bits")

                    AILabel(text: "Picked from the chat")
                    VStack(spacing: 8) {
                        ForEach(picks) { pick in
                            HStack(spacing: 12) {
                                if let scene = pick.scene {
                                    Thumb(scene: scene, size: 48, radius: 12)
                                } else {
                                    Image(systemName: pick.kind == "Poll" ? "chart.bar.fill" : "quote.opening")
                                        .foregroundStyle(FX.violet)
                                        .frame(width: 48, height: 48)
                                        .background(.white.opacity(0.6), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pick.text).font(.fx(14, .semibold)).foregroundStyle(FX.ink).lineLimit(1)
                                    Text("\(pick.kind) · \(pick.who.name)").font(.fx(11)).foregroundStyle(FX.muted)
                                }
                                Spacer()
                                IconButton(systemName: "arrow.triangle.2.circlepath", label: "Swap", style: .soft, size: 32)
                                IconButton(systemName: "xmark", label: "Remove", style: .soft, size: 32) {
                                    withAnimation(.snappy) { picks.removeAll { $0 == pick } }
                                }
                            }
                            .padding(10)
                            .glass(18)
                        }
                    }

                    SectionLabel(text: "Post it as")
                    VStack(spacing: 8) {
                        ForEach(formats.indices, id: \.self) { i in
                            Button { format = i } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: formats[i].0)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(format == i ? .white : FX.violet)
                                        .frame(width: 38, height: 38)
                                        .background(format == i ? FX.violet : FX.violet.opacity(0.12), in: Circle())
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(formats[i].1).font(.fx(15, .bold)).foregroundStyle(FX.ink)
                                        Text(formats[i].2).font(.fx(12)).foregroundStyle(FX.muted)
                                    }
                                    Spacer()
                                    if format == i { Image(systemName: "checkmark.circle.fill").foregroundStyle(FX.violet) }
                                }
                                .padding(12)
                                .glass(18, tint: .white.opacity(format == i ? 0.7 : 0.35))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack {
                        Text("Everyone in Café can see it").font(.fx(12)).foregroundStyle(FX.muted)
                        Spacer()
                        IconButton(systemName: "paperplane.fill", label: "Post", style: .primary, size: 58) {
                            withAnimation(.snappy) { done = true }
                        }
                    }
                    .padding(.bottom, 20)
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)

            if done {
                ZStack {
                    Color.black.opacity(0.15).ignoresSafeArea()
                    VStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 48)).foregroundStyle(FX.green)
                        Text("Posted to Café").font(.fx(20, .bold)).foregroundStyle(FX.ink)
                        Button("Back to chat") { dismiss() }
                            .font(.fx(14, .semibold)).foregroundStyle(FX.violet)
                    }
                    .padding(28)
                    .glass(28, tint: .white.opacity(0.8))
                }
                .transition(.opacity)
            }
        }
    }
}
