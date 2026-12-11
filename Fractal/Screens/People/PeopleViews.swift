import SwiftUI

// MARK: - A friend's star, zoomed in: their rooms

struct StarRoomsView: View {
    var person: Person

    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        BackButton()
                        Spacer()
                        IconButton(systemName: "ellipsis", label: "More", size: 40)
                    }

                    VStack(spacing: 8) {
                        ZStack {
                            Circle().fill(person.color.opacity(0.35)).frame(width: 150, height: 150).blur(radius: 20)
                            Avatar(color: person.color, size: 96, ring: person.hasNewStatus)
                        }
                        Text(person.name).font(.fx(26, .bold)).foregroundStyle(FX.ink)
                        Text(person.note.isEmpty ? "In your sky" : person.note)
                            .font(.fx(13)).foregroundStyle(FX.muted)
                    }
                    .frame(maxWidth: .infinity)

                    if person.hasNewStatus {
                        HStack(spacing: 12) {
                            Thumb(scene: .city, size: 54, radius: 14)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("New status · 2h").font(.fx(12, .bold)).foregroundStyle(FX.violet)
                                Text("Back in the city, missing the sea").font(.fx(14, .semibold)).foregroundStyle(FX.ink)
                            }
                            Spacer()
                            IconButton(systemName: "heart", label: "Like status", style: .soft, size: 36)
                        }
                        .padding(12)
                        .glass(20)
                    }

                    SectionLabel(text: "Rooms")
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        NavigationLink(value: Route.chat(person)) {
                            room(icon: "bubble.left.and.bubble.right.fill", color: FX.violet, title: "Chat", detail: "2 new")
                        }
                        room(icon: "photo.on.rectangle", color: FX.pink, title: "Shared", detail: "128 photos")
                        NavigationLink(value: Route.groupRooms) {
                            room(icon: "airplane", color: FX.teal, title: "Plans", detail: "Goa trip")
                        }
                        room(icon: "clock.arrow.circlepath", color: FX.gold, title: "Memories", detail: "4 years")
                    }
                    .buttonStyle(.plain)

                    HStack(alignment: .top, spacing: 10) {
                        AISpark(size: 24)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Birthday on Sunday").font(.fx(14, .bold)).foregroundStyle(FX.ink)
                            Text("Rohan and Aisha are planning a surprise. Want in?")
                                .font(.fx(13)).foregroundStyle(FX.aiText)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glass(20, tint: FX.peach.opacity(0.18))
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func room(icon: String, color: Color, title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(color, in: Circle())
            Text(title).font(.fx(16, .bold)).foregroundStyle(FX.ink)
            Text(detail).font(.fx(12)).foregroundStyle(FX.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glass(22)
    }
}

// MARK: - One continuous conversation

struct ChatMessage: Identifiable, Hashable {
    let id = UUID()
    var text: String
    var mine: Bool
    var byTwin = false
    var photo: PhotoKind? = nil
}

struct ChatRoomView: View {
    var person: Person
    @State private var draft = ""
    @State private var messages: [ChatMessage]
    @State private var showAssist = false

    init(person: Person) {
        self.person = person
        var seed: [ChatMessage] = [
            .init(text: "Did you see the villa pics?", mine: false),
            .init(text: "The one with the pool? Yes!! 😍", mine: true),
            .init(text: "", mine: false, photo: .villa),
            .init(text: "Rohan says we book by Sunday", mine: false),
        ]
        if person.isAI {
            seed = [
                .init(text: "Hi! I'm Chef Ravi, an AI character. What's in your fridge?", mine: false),
                .init(text: "Coconut milk, spinach, some rice", mine: true),
                .init(text: "Perfect — a 20-minute coconut curry. Want the steps?", mine: false),
            ]
        } else if person.id == "mom" {
            seed = [
                .init(text: "Beta, coming for dinner?", mine: false),
                .init(text: "Yes, home by 8 for dinner", mine: true, byTwin: true),
            ]
        }
        _messages = State(initialValue: seed)
    }

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            VStack(spacing: 0) {
                header
                sharedStrip
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 10) {
                            Text("Today").font(.fx(11, .bold)).foregroundStyle(FX.muted).padding(.top, 8)
                            ForEach(messages) { m in
                                MessageRow(message: m, color: person.color).id(m.id)
                            }
                        }
                        .screenPadding()
                        .padding(.bottom, 12)
                    }
                    .scrollIndicators(.hidden)
                    .onChange(of: messages.count) {
                        if let last = messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }
                if showAssist { assistBar }
                composer
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            BackButton()
            Avatar(color: person.color, size: 38)
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Text(person.name).font(.fx(16, .bold)).foregroundStyle(FX.ink)
                    if person.isAI { ReasonTag(text: "AI character", color: FX.coral) }
                }
                HStack(spacing: 4) {
                    Image(systemName: "lock.fill").font(.system(size: 9))
                    Text("End-to-end encrypted").font(.fx(11))
                }
                .foregroundStyle(FX.green)
            }
            Spacer()
            IconButton(systemName: "phone", label: "Call", size: 38)
            IconButton(systemName: "video", label: "Video call", size: 38)
        }
        .screenPadding()
        .padding(.vertical, 8)
    }

    private var sharedStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                stripChip(icon: "photo", text: "128 shared")
                stripChip(icon: "link", text: "Villa #2")
                stripChip(icon: "calendar", text: "Goa · 14 Jan")
                stripChip(icon: "music.note", text: "3 songs")
            }
            .screenPadding()
        }
        .scrollIndicators(.hidden)
        .padding(.bottom, 4)
    }

    private func stripChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 11, weight: .semibold))
            Text(text).font(.fx(12, .semibold))
        }
        .foregroundStyle(FX.ink)
        .padding(.horizontal, 10).padding(.vertical, 6)
        .glassCapsule()
    }

    private var assistBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            AILabel(text: "Reply ideas")
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(["Booking it tonight!", "Can we split 6 ways?", "Pool day, day one 🏊"], id: \.self) { idea in
                        Button { draft = idea } label: {
                            Text(idea).font(.fx(13, .medium)).foregroundStyle(FX.aiText)
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(FX.peach.opacity(0.22), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .padding(12)
        .glass(20, tint: .white.opacity(0.55))
        .screenPadding()
        .padding(.bottom, 6)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var composer: some View {
        HStack(spacing: 8) {
            IconButton(systemName: "plus", label: "Attach", size: 40)
            TextField("Message", text: $draft, axis: .vertical)
                .font(.fx(15))
                .lineLimit(1...4)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .glass(20, tint: .white.opacity(0.6))
            IconButton(systemName: "sparkle", label: "AI reply ideas", style: .ai, size: 40) {
                withAnimation(.snappy) { showAssist.toggle() }
            }
            IconButton(systemName: "arrow.up", label: "Send", style: .primary, size: 40) { send() }
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .screenPadding()
        .padding(.vertical, 8)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messages.append(.init(text: text, mine: true))
        draft = ""
        showAssist = false
        let reply = person.isAI ? "Great — start with the onions, 5 minutes on medium." : "Haha yes 🙌"
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            messages.append(.init(text: reply, mine: false))
        }
    }
}

struct MessageRow: View {
    var message: ChatMessage
    var color: Color

    var body: some View {
        HStack(alignment: .bottom) {
            if message.mine { Spacer(minLength: 50) }
            VStack(alignment: message.mine ? .trailing : .leading, spacing: 4) {
                if let photo = message.photo {
                    PhotoPrint(scene: photo, width: 200, height: 150, tilt: message.mine ? 2 : -2, radius: 18)
                } else {
                    Text(message.text)
                        .font(.fx(15))
                        .foregroundStyle(message.mine ? .white : FX.ink)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background {
                            if message.mine {
                                RoundedRectangle(cornerRadius: 20, style: .continuous).fill(FX.violet)
                            }
                        }
                        .modifier(TheirBubble(enabled: !message.mine))
                }
                if message.byTwin {
                    HStack(spacing: 4) {
                        AISpark(size: 14)
                        Text("Sent by your Twin").font(.fx(10, .semibold)).foregroundStyle(FX.aiText)
                    }
                }
            }
            if !message.mine { Spacer(minLength: 50) }
        }
    }
}

private struct TheirBubble: ViewModifier {
    var enabled: Bool
    @ViewBuilder func body(content: Content) -> some View {
        if enabled { content.glass(20, tint: .white.opacity(0.6)) } else { content }
    }
}
