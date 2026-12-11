import SwiftUI

/// Sky: your people as stars, groups as constellations, upcoming things as planets.
struct SkyView: View {
    @State private var mode = 0 // 0 = Now & memories, 1 = Upcoming

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            OrbBackground(variant: 1)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        ScreenTitle(eyebrow: "Your people", title: "Sky")
                        Spacer()
                        IconButton(systemName: "magnifyingglass", label: "Search", size: 40)
                    }
                    ModeSwitch(options: ["Now & memories", "Upcoming"], selection: $mode)

                    if mode == 0 {
                        SkyNowView()
                    } else {
                        SkyUpcomingView()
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
}

struct ModeSwitch: View {
    var options: [String]
    @Binding var selection: Int
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options.indices, id: \.self) { i in
                Button {
                    withAnimation(.snappy) { selection = i }
                } label: {
                    Text(options[i])
                        .font(.fx(13, .semibold))
                        .foregroundStyle(selection == i ? .white : FX.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background {
                            if selection == i {
                                Capsule().fill(FX.violet).matchedGeometryEffect(id: "sel", in: ns)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .glassCapsule(tint: .white.opacity(0.5))
    }
}

// MARK: - Now & memories

struct SkyNowView: View {
    private struct StarSpot: Identifiable {
        let person: Person
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        var id: String { person.id }
    }

    private let stars: [StarSpot] = [
        .init(person: Sample.meera, x: 0.30, y: 0.30, size: 58),
        .init(person: Sample.rohan, x: 0.68, y: 0.22, size: 46),
        .init(person: Sample.aisha, x: 0.78, y: 0.55, size: 44),
        .init(person: Sample.kabir, x: 0.45, y: 0.62, size: 40),
        .init(person: Sample.mom, x: 0.16, y: 0.72, size: 52),
        .init(person: Sample.dev, x: 0.86, y: 0.86, size: 30),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                ZStack(alignment: .topLeading) {
                    // Goa trip constellation lines
                    Path { p in
                        let pts = [stars[0], stars[1], stars[2], stars[3], stars[0]].map { CGPoint(x: $0.x * w, y: $0.y * h) }
                        p.addLines(pts)
                    }
                    .stroke(FX.violet.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [4, 5]))

                    NavigationLink(value: Route.groupRooms) {
                        HStack(spacing: 6) {
                            Image(systemName: "airplane").font(.system(size: 11, weight: .bold))
                            Text("Goa trip · 42 new").font(.fx(12, .bold))
                        }
                        .foregroundStyle(FX.violet)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .glassCapsule(tint: .white.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                    .position(x: 0.56 * w, y: 0.42 * h)

                    ForEach(stars) { s in
                        NavigationLink(value: Route.star(s.person)) {
                            VStack(spacing: 4) {
                                ZStack {
                                    Circle().fill(s.person.color.opacity(0.35)).frame(width: s.size + 18, height: s.size + 18).blur(radius: 8)
                                    Avatar(color: s.person.color, size: s.size, ring: s.person.hasNewStatus, dashed: s.person.fading)
                                }
                                Text(s.person.name).font(.fx(11, .semibold))
                                    .foregroundStyle(s.person.fading ? FX.muted : FX.ink)
                            }
                        }
                        .buttonStyle(.plain)
                        .position(x: s.x * w, y: s.y * h)
                        .accessibilityLabel(s.person.name)
                    }

                    // Movie night print pinned in the sky
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Movie night").font(.fx(11, .bold)).foregroundStyle(FX.ink)
                        Text("Sat · 7 pm").font(.fx(10, .medium)).foregroundStyle(FX.muted)
                    }
                    .padding(8)
                    .glass(12, tint: .white.opacity(0.7))
                    .rotationEffect(.degrees(4))
                    .position(x: 0.2 * w, y: 0.08 * h)
                }
            }
            .frame(height: 380)
            .padding(8)
            .glass(28, tint: .white.opacity(0.25))

            HStack(spacing: 8) {
                legend(color: FX.violet, text: "Ring = new status")
                legend(color: Color(hex: 0xA9A6BC), text: "Dashed = drifting apart")
            }

            SectionLabel(text: "A year ago today")
            HStack(spacing: 12) {
                Thumb(scene: .beach, size: 60, radius: 16)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Beach day with Meera and Rohan").font(.fx(15, .semibold)).foregroundStyle(FX.ink)
                    HStack(spacing: 6) {
                        AISpark(size: 16)
                        Text("Send it to them?").font(.fx(12, .medium)).foregroundStyle(FX.aiText)
                    }
                }
                Spacer()
                IconButton(systemName: "paperplane", label: "Share memory", style: .soft, size: 38)
            }
            .padding(12)
            .glass(20)
        }
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 5) {
            Circle().stroke(color, lineWidth: 2).frame(width: 10, height: 10)
            Text(text).font(.fx(11, .medium)).foregroundStyle(FX.muted)
        }
    }
}

// MARK: - Upcoming: planets approaching you

struct SkyUpcomingView: View {
    @State private var showAll = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            orbit
            Text("Closer = sooner  ·  bigger = more talked about  ·  ♥ = you wished last year")
                .font(.fx(11, .medium)).foregroundStyle(FX.muted)

            SectionLabel(text: "Next up", trailing: showAll ? "All 9" : "+5 further out")
            ForEach(Sample.upcoming) { event in
                ticket(event)
            }
            if showAll {
                ForEach(["Mom & Dad's anniversary · 28 Dec", "New Year at Aisha's · 31 Dec", "Kabir's gig · 3 Jan", "Office offsite · 9 Jan", "Rohan's housewarming · 11 Jan"], id: \.self) { line in
                    HStack {
                        Circle().fill(FX.lilac).frame(width: 10, height: 10)
                        Text(line).font(.fx(14, .medium)).foregroundStyle(FX.ink)
                        Spacer()
                    }
                    .padding(12)
                    .glass(16)
                }
            }
            Button {
                withAnimation(.snappy) { showAll.toggle() }
            } label: {
                HStack {
                    Text(showAll ? "Show fewer" : "Show all 9").font(.fx(14, .semibold))
                    Image(systemName: showAll ? "chevron.up" : "chevron.down").font(.system(size: 12, weight: .bold))
                }
                .foregroundStyle(FX.violet)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .glassCapsule()
            }
            .buttonStyle(.plain)
        }
    }

    private var orbit: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0.1 * w, y: 0.85 * h))
                    p.addQuadCurve(to: CGPoint(x: 0.92 * w, y: 0.15 * h), control: CGPoint(x: 0.25 * w, y: 0.1 * h))
                }
                .stroke(FX.violet.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [5, 6]))

                VStack(spacing: 3) {
                    Avatar(color: Sample.me.color, size: 44, ring: true)
                    Text("You").font(.fx(11, .bold)).foregroundStyle(FX.ink)
                }
                .position(x: 0.1 * w, y: 0.85 * h)

                planet(Sample.upcoming[0], size: 50, x: 0.24 * w, y: 0.5 * h, heart: false)
                planet(Sample.upcoming[1], size: 58, x: 0.42 * w, y: 0.24 * h, heart: true)
                planet(Sample.upcoming[2], size: 82, x: 0.76 * w, y: 0.2 * h, heart: false)
            }
        }
        .frame(height: 250)
        .padding(8)
        .glass(28, tint: .white.opacity(0.25))
    }

    private func planet(_ e: UpcomingEvent, size: CGFloat, x: CGFloat, y: CGFloat, heart: Bool) -> some View {
        VStack(spacing: 4) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(RadialGradient(colors: [e.color.opacity(0.65), e.color], center: .topLeading, startRadius: 2, endRadius: size))
                    .frame(width: size, height: size)
                    .shadow(color: e.color.opacity(0.45), radius: 12)
                if heart {
                    Image(systemName: "heart.fill").font(.system(size: 12)).foregroundStyle(FX.pink)
                        .padding(4).background(.white, in: Circle())
                }
            }
            Text("\(e.title) · \(e.countdown)").font(.fx(10, .bold)).foregroundStyle(FX.ink)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(.white.opacity(0.7), in: Capsule())
        }
        .position(x: x, y: y)
    }

    private func ticket(_ e: UpcomingEvent) -> some View {
        let route: Route = e.id == "goa" ? .groupRooms : (e.id == "bday" ? .star(Sample.meera) : .groupChat)
        return NavigationLink(value: route) {
            HStack(spacing: 12) {
                DateTile(month: e.month, day: e.day, color: e.color)
                VStack(alignment: .leading, spacing: 4) {
                    Text(e.title).font(.fx(15, .bold)).foregroundStyle(FX.ink)
                    Text(e.detail).font(.fx(12)).foregroundStyle(FX.muted).lineLimit(1)
                    HStack(spacing: 4) {
                        ForEach(e.reasons, id: \.self) { ReasonTag(text: $0, color: e.color) }
                    }
                }
                Spacer(minLength: 4)
                Text(e.countdown).font(.fx(13, .heavy)).foregroundStyle(e.color)
            }
            .padding(12)
            .glass(20)
        }
        .buttonStyle(.plain)
    }
}
