import SwiftUI

// MARK: - A group (constellation), zoomed in: its rooms

struct GroupRoomsView: View {
    private let group = Sample.goaTrip

    var body: some View {
        ZStack {
            OrbBackground(variant: 0)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        BackButton()
                        Spacer()
                        IconButton(systemName: "person.badge.plus", label: "Invite", size: 40)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Constellation · \(group.members.count) people").font(.fx(13, .medium)).foregroundStyle(FX.muted)
                        Text(group.name).font(.fx(30, .bold)).foregroundStyle(FX.ink)
                        AvatarStack(colors: group.members.prefix(5).map(\.color), size: 30, extra: max(0, group.members.count - 5))
                    }

                    NavigationLink(value: Route.groupChat) {
                        bigRoom
                    }
                    .buttonStyle(.plain)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        NavigationLink(value: Route.board) {
                            room(icon: "square.grid.2x2.fill", color: FX.violet, title: "Trip board", detail: "9 ideas · 14–18 Jan")
                        }
                        NavigationLink(value: Route.availability) {
                            room(icon: "calendar.badge.clock", color: FX.teal, title: "Who's free", detail: "4 of 6 set")
                        }
                        room(icon: "photo.stack", color: FX.pink, title: "Photos", detail: "Opens on the trip")
                        NavigationLink(value: Route.thread) {
                            room(icon: "text.bubble.fill", color: FX.gold, title: "Villa thread", detail: "18 replies")
                        }
                    }
                    .buttonStyle(.plain)

                    HStack(alignment: .top, spacing: 10) {
                        AISpark(size: 24)
                        Text("Lounge is busy about the villa. Villa #2 has 4 votes — book by Sunday to keep the price.")
                            .font(.fx(13)).foregroundStyle(FX.aiText)
                    }
                    .padding(14)
                    .glass(20, tint: FX.peach.opacity(0.18))
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var bigRoom: some View {
        HStack(spacing: 14) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(FX.coral, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text("Lounge").font(.fx(18, .bold)).foregroundStyle(FX.ink)
                Text("Kabir: villa or hostel, final answer?").font(.fx(13)).foregroundStyle(FX.muted).lineLimit(1)
            }
            Spacer()
            CountBadge(count: 42, color: FX.coral)
        }
        .padding(16)
        .glass(24, tint: .white.opacity(0.5))
    }

    private func room(icon: String, color: Color, title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(color, in: Circle())
            Text(title).font(.fx(15, .bold)).foregroundStyle(FX.ink)
            Text(detail).font(.fx(12)).foregroundStyle(FX.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glass(22)
    }
}

// MARK: - Trip board

struct TripIdea: Identifiable, Hashable {
    let id = UUID()
    var title: String
    var by: Person
    var votes: Int
    var day: Int? // nil = "any time"
    var scene: PhotoKind? = nil
    var price: String? = nil
}

struct TripBoardView: View {
    @State private var timed = true
    @State private var ideas: [TripIdea] = [
        .init(title: "Villa #2 in Assagao", by: Sample.rohan, votes: 4, day: 0, scene: .villa, price: "₹4,200 / night"),
        .init(title: "Sunset at Chapora Fort", by: Sample.meera, votes: 3, day: 0, scene: .sunset),
        .init(title: "Beach shack lunch, Vagator", by: Sample.aisha, votes: 2, day: 1, scene: .beach),
        .init(title: "Saturday night market", by: Sample.kabir, votes: 5, day: 2),
        .init(title: "Dudhsagar falls trip", by: Sample.me, votes: 1, day: 3, price: "₹2,100 each"),
    ]
    @State private var newIdea = ""

    private let days = ["Wed 14", "Thu 15", "Fri 16", "Sat 17", "Sun 18"]

    var body: some View {
        ZStack {
            OrbBackground(variant: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        BackButton()
                        Spacer()
                        NavigationLink(value: Route.availability) {
                            HStack(spacing: 6) {
                                Image(systemName: "person.2.fill").font(.system(size: 12))
                                Text("6 going").font(.fx(13, .bold))
                            }
                            .foregroundStyle(FX.ink)
                            .padding(.horizontal, 12).padding(.vertical, 9)
                            .glassCapsule()
                        }
                        .buttonStyle(.plain)
                    }
                    ScreenTitle(eyebrow: "Goa trip · 14–18 Jan", title: "Trip board")

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(timed ? "Plan by day" : "Any time").font(.fx(14, .bold)).foregroundStyle(FX.ink)
                            Text(timed ? "Ideas sit on the days you pick" : "No dates — we'll know when").font(.fx(12)).foregroundStyle(FX.muted)
                        }
                        Spacer()
                        FXToggle(isOn: $timed.animation(.snappy))
                    }
                    .padding(14)
                    .glass(20)

                    if timed {
                        ForEach(days.indices, id: \.self) { d in
                            dayColumn(d)
                        }
                    } else {
                        ForEach(ideas.sorted { $0.votes > $1.votes }) { idea in
                            IdeaCard(idea: idea)
                        }
                    }

                    if timed { aiSuggestion }

                    HStack(spacing: 8) {
                        TextField("Add an idea for everyone", text: $newIdea)
                            .font(.fx(15))
                            .padding(.horizontal, 14).padding(.vertical, 12)
                            .glass(18, tint: .white.opacity(0.6))
                        IconButton(systemName: "plus", label: "Add idea", style: .primary, size: 46) {
                            let t = newIdea.trimmingCharacters(in: .whitespaces)
                            guard !t.isEmpty else { return }
                            withAnimation(.snappy) {
                                ideas.append(.init(title: t, by: Sample.me, votes: 0, day: timed ? 4 : nil))
                            }
                            newIdea = ""
                        }
                    }

                    HStack(spacing: 10) {
                        Image(systemName: "ticket").foregroundStyle(FX.muted)
                        Text("Soon: prices and bookings from Klook, Headout and more.")
                            .font(.fx(12)).foregroundStyle(FX.muted)
                    }
                    .padding(.bottom, 20)
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func dayColumn(_ d: Int) -> some View {
        let dayIdeas = ideas.filter { $0.day == d }
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(days[d]).font(.fx(13, .heavy)).foregroundStyle(FX.violet)
                Rectangle().fill(FX.violet.opacity(0.2)).frame(height: 1)
            }
            if dayIdeas.isEmpty {
                Text("Free day").font(.fx(13)).foregroundStyle(FX.muted).padding(.leading, 4)
            }
            ForEach(dayIdeas) { idea in
                NavigationLink(value: Route.thread) {
                    IdeaCard(idea: idea)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var aiSuggestion: some View {
        VStack(alignment: .leading, spacing: 10) {
            AILabel(text: "Fits your free Friday")
            HStack(spacing: 12) {
                Thumb(scene: .beach, size: 56, radius: 14)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Sunset cruise, Mandovi").font(.fx(15, .bold)).foregroundStyle(FX.ink)
                    Text("~₹1,500 each · 4–6 pm").font(.fx(12)).foregroundStyle(FX.muted)
                }
                Spacer()
                IconButton(systemName: "plus", label: "Add to Friday", style: .ai, size: 38) {
                    withAnimation(.snappy) {
                        ideas.append(.init(title: "Sunset cruise, Mandovi", by: Sample.me, votes: 0, day: 2, scene: .beach, price: "~₹1,500 each"))
                    }
                }
            }
        }
        .padding(14)
        .glass(22, tint: FX.peach.opacity(0.16))
    }
}

struct IdeaCard: View {
    var idea: TripIdea

    var body: some View {
        HStack(spacing: 12) {
            if let scene = idea.scene {
                Thumb(scene: scene, size: 56, radius: 14)
            } else {
                Image(systemName: "lightbulb.fill").foregroundStyle(FX.gold)
                    .frame(width: 56, height: 56)
                    .background(.white.opacity(0.6), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(idea.title).font(.fx(15, .bold)).foregroundStyle(FX.ink)
                HStack(spacing: 6) {
                    Avatar(color: idea.by.color, size: 16)
                    Text(idea.by.name).font(.fx(11, .medium)).foregroundStyle(FX.muted)
                    if let price = idea.price {
                        Text("· \(price)").font(.fx(11, .medium)).foregroundStyle(FX.muted)
                    }
                }
            }
            Spacer(minLength: 4)
            VStack(spacing: 2) {
                Image(systemName: "arrow.up").font(.system(size: 11, weight: .bold))
                Text("\(idea.votes)").font(.fx(13, .bold))
            }
            .foregroundStyle(FX.violet)
            .frame(width: 38, height: 44)
            .background(FX.violet.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .padding(10)
        .glass(20)
    }
}

// MARK: - Thread on one idea

struct ThreadView: View {
    var body: some View {
        ZStack {
            OrbBackground(variant: 2)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack { BackButton(); Spacer() }
                    PhotoScene(scene: .villa)
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.white, lineWidth: 3))
                    Text("Villa #2 in Assagao").font(.fx(24, .bold)).foregroundStyle(FX.ink)
                    Text("₹4,200 / night · pool · sleeps 6").font(.fx(13)).foregroundStyle(FX.muted)

                    HStack(alignment: .top, spacing: 10) {
                        AISpark(size: 22)
                        Text("Summary: 4 for, Kabir wants something cheaper, Aisha asks about parking. Price holds till Sunday.")
                            .font(.fx(13)).foregroundStyle(FX.aiText)
                    }
                    .padding(14)
                    .glass(18, tint: FX.peach.opacity(0.18))

                    ForEach(Array(replies.enumerated()), id: \.offset) { _, r in
                        HStack(alignment: .top, spacing: 10) {
                            Avatar(color: r.0.color, size: 32)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(r.0.name).font(.fx(12, .bold)).foregroundStyle(FX.ink)
                                Text(r.1).font(.fx(14)).foregroundStyle(FX.ink)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .glass(18)
                    }
                }
                .screenPadding()
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var replies: [(Person, String)] {
        [
            (Sample.rohan, "Pool + 3 rooms, this is the one"),
            (Sample.meera, "Yes!! Booking-day energy"),
            (Sample.kabir, "Bit pricey? Hostel is ₹900"),
            (Sample.aisha, "Is there parking for the scooters?"),
        ]
    }
}

// MARK: - Availability

struct AvailabilityView: View {
    @State private var mine: Set<Int> = [0, 1, 2, 3, 4]
    private let days = ["Wed 14", "Thu 15", "Fri 16", "Sat 17", "Sun 18"]
    private let others: [(Person, Set<Int>?)] = [
        (Sample.meera, [0, 1, 2, 3, 4]),
        (Sample.rohan, [0, 1, 2, 3]),
        (Sample.aisha, [1, 2, 3, 4]),
        (Sample.kabir, nil),
        (Sample.dev, nil),
    ]

    var body: some View {
        ZStack {
            OrbBackground(variant: 0)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack { BackButton(); Spacer() }
                    ScreenTitle(eyebrow: "Goa trip", title: "Who's free")

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Tap your days").font(.fx(13, .bold)).foregroundStyle(FX.ink)
                        HStack(spacing: 6) {
                            ForEach(days.indices, id: \.self) { d in
                                Button {
                                    if mine.contains(d) { mine.remove(d) } else { mine.insert(d) }
                                } label: {
                                    Text(days[d])
                                        .font(.fx(12, .bold))
                                        .foregroundStyle(mine.contains(d) ? .white : FX.ink)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(mine.contains(d) ? AnyShapeStyle(FX.violet) : AnyShapeStyle(Color.white.opacity(0.6)),
                                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(14)
                    .glass(22)

                    SectionLabel(text: "Everyone", trailing: "4 of 6 set")
                    ForEach(Array(others.enumerated()), id: \.offset) { _, row in
                        HStack(spacing: 10) {
                            Avatar(color: row.0.color, size: 32)
                            Text(row.0.name).font(.fx(14, .semibold)).foregroundStyle(FX.ink).frame(width: 60, alignment: .leading)
                            if let set = row.1 {
                                HStack(spacing: 4) {
                                    ForEach(days.indices, id: \.self) { d in
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(set.contains(d) ? FX.teal : FX.ink.opacity(0.08))
                                            .frame(height: 22)
                                    }
                                }
                            } else {
                                Text("Not set yet").font(.fx(12)).foregroundStyle(FX.muted)
                                Spacer()
                                IconButton(systemName: "hand.wave", label: "Nudge \(row.0.name)", style: .soft, size: 32)
                            }
                        }
                        .padding(10)
                        .glass(18)
                    }

                    HStack(alignment: .top, spacing: 10) {
                        AISpark(size: 22)
                        Text("Thu–Sat works for everyone who answered. Nudge Kabir and Dev?")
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
}
