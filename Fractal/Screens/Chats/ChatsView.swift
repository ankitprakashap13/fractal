import SwiftUI

struct ChatsView: View {
    @State private var asGraph = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        ScreenTitle(eyebrow: "3 need you", title: "Chats")
                        Spacer()
                        HStack(spacing: 8) {
                            IconButton(systemName: asGraph ? "list.bullet" : "circle.hexagongrid", label: asGraph ? "Show as list" : "Show as bubbles", size: 40) {
                                withAnimation(.snappy) { asGraph.toggle() }
                            }
                            NavigationLink(value: Route.newChat) {
                                IconFace(systemName: "square.and.pencil", style: .primary, size: 40)
                            }
                            .accessibilityLabel("New chat")
                        }
                    }

                    needsYou

                    if asGraph {
                        ChatsGraph()
                    } else {
                        VStack(spacing: 8) {
                            ForEach(Sample.chats) { chat in
                                NavigationLink(value: chat.isGroup ? Route.groupChat : Route.chat(chat.person)) {
                                    ChatRow(chat: chat)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Color.clear.frame(height: 90)
                }
                .screenPadding()
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)

            AIFab()
                .padding(.trailing, 20)
                .padding(.bottom, 92)
        }
    }

    private var needsYou: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                NavigationLink(value: Route.groupChat) {
                    needCard(color: FX.peach, title: "Café", line: "Vote: which movie Saturday?", icon: "checklist")
                }
                NavigationLink(value: Route.chat(Sample.mom)) {
                    needCard(color: FX.lilac, title: "Mom", line: "Twin replied — check it", icon: "sparkle")
                }
                NavigationLink(value: Route.chat(Sample.aisha)) {
                    needCard(color: FX.mint, title: "Aisha", line: "3 photos for you", icon: "photo")
                }
            }
            .buttonStyle(.plain)
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
    }

    private func needCard(color: Color, title: String, line: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Avatar(color: color, size: 30)
                Spacer()
                Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundStyle(FX.violet)
            }
            Text(title).font(.fx(14, .bold)).foregroundStyle(FX.ink)
            Text(line).font(.fx(12)).foregroundStyle(FX.muted).lineLimit(2)
        }
        .frame(width: 150, alignment: .leading)
        .padding(12)
        .glass(20, tint: color.opacity(0.18))
    }
}

struct ChatRow: View {
    var chat: ChatPreview

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                Avatar(color: chat.person.color, size: 46, dashed: chat.person.fading)
                if chat.person.isAI { AISpark(size: 18) }
                if chat.isGroup {
                    Image(systemName: "person.3.fill").font(.system(size: 8))
                        .foregroundStyle(.white).frame(width: 18, height: 18)
                        .background(FX.ink, in: Circle())
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(chat.person.name).font(.fx(15, .bold)).foregroundStyle(FX.ink)
                HStack(spacing: 4) {
                    if chat.twinReplied { AISpark(size: 14) }
                    Text(chat.lastLine).font(.fx(13))
                        .foregroundStyle(chat.twinReplied ? FX.aiText : FX.muted)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 6) {
                Text(chat.time).font(.fx(11, .medium)).foregroundStyle(FX.muted)
                if chat.unread > 0 { CountBadge(count: chat.unread) }
            }
        }
        .padding(12)
        .glass(20)
    }
}

/// Chats as bubbles: bigger = more active. Tap one to open it.
struct ChatsGraph: View {
    private let spots: [(CGFloat, CGFloat)] = [(0.30, 0.28), (0.70, 0.26), (0.24, 0.70), (0.62, 0.62), (0.84, 0.84), (0.50, 0.92)]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                ForEach(Array(Sample.chats.enumerated()), id: \.element.id) { i, chat in
                    let size = 56 + 70 * chat.activity
                    NavigationLink(value: chat.isGroup ? Route.groupChat : Route.chat(chat.person)) {
                        ZStack(alignment: .topTrailing) {
                            VStack(spacing: 2) {
                                Text(chat.person.name).font(.fx(13, .bold)).foregroundStyle(FX.ink)
                                if chat.isGroup {
                                    Text("group").font(.fx(10)).foregroundStyle(FX.muted)
                                }
                            }
                            .frame(width: size, height: size)
                            .background(
                                Circle().fill(RadialGradient(colors: [.white.opacity(0.9), chat.person.color.opacity(0.75)], center: .topLeading, startRadius: 4, endRadius: size))
                            )
                            .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                            .shadow(color: chat.person.color.opacity(0.4), radius: 10, y: 6)
                            if chat.unread > 0 { CountBadge(count: chat.unread) }
                        }
                    }
                    .buttonStyle(.plain)
                    .position(x: spots[i % spots.count].0 * w, y: spots[i % spots.count].1 * h)
                }
            }
        }
        .frame(height: 420)
    }
}

// MARK: - Start a new chat

struct NewChatView: View {
    @State private var query = ""

    private var people: [Person] {
        let all = [Sample.meera, Sample.rohan, Sample.aisha, Sample.kabir, Sample.mom, Sample.dev]
        return query.isEmpty ? all : all.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        BackButton()
                        Spacer()
                    }
                    ScreenTitle(title: "New chat")
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(FX.muted)
                        TextField("Name, @handle or phone", text: $query)
                            .font(.fx(15))
                            .textInputAutocapitalization(.never)
                    }
                    .padding(14)
                    .glass(18, tint: .white.opacity(0.6))

                    HStack(spacing: 10) {
                        quickAction(icon: "person.3.fill", color: FX.violet, title: "New group")
                        quickAction(icon: "qrcode", color: FX.teal, title: "Scan code")
                        quickAction(icon: "sparkle", color: FX.coral, title: "AI character")
                    }

                    SectionLabel(text: "From your sky")
                    VStack(spacing: 8) {
                        ForEach(people) { p in
                            NavigationLink(value: Route.chat(p)) {
                                HStack(spacing: 12) {
                                    Avatar(color: p.color, size: 42, dashed: p.fading)
                                    Text(p.name).font(.fx(15, .semibold)).foregroundStyle(FX.ink)
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(FX.muted)
                                }
                                .padding(12)
                                .glass(18)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack(alignment: .top, spacing: 10) {
                        AISpark(size: 22)
                        Text("You and Dev haven't talked in 3 weeks. Say hi about Sunday's match?")
                            .font(.fx(13)).foregroundStyle(FX.aiText)
                    }
                    .padding(14)
                    .glass(18, tint: FX.peach.opacity(0.18))
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func quickAction(icon: String, color: Color, title: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white).frame(width: 42, height: 42)
                .background(color, in: Circle())
            Text(title).font(.fx(12, .semibold)).foregroundStyle(FX.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glass(20)
    }
}
