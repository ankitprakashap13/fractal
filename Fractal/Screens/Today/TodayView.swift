import SwiftUI

struct TodayView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            OrbBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    suggestionStack
                    if model.hasPostedToday {
                        postedToday
                    }
                    dayStrip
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

    private var header: some View {
        HStack(alignment: .top) {
            ScreenTitle(eyebrow: "Friday, 11 December", title: "Today")
            Spacer()
            HStack(spacing: 8) {
                IconButton(systemName: "bell", label: "Notifications", size: 40)
                Avatar(color: Sample.me.color, size: 40, ring: true)
            }
        }
    }

    // MARK: Suggested from today's camera roll

    private var suggestionStack: some View {
        Button { model.showCreate = true } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    AILabel(text: model.hasPostedToday ? "3 new since your last post" : "5 from today")
                    Spacer()
                    Image(systemName: "photo.on.rectangle.angled")
                        .foregroundStyle(FX.muted)
                }
                ZStack {
                    PhotoPrint(scene: .park, width: 130, height: 160, tilt: -9).offset(x: -85, y: 10)
                    PhotoPrint(scene: .dog, width: 130, height: 160, tilt: 8).offset(x: 85, y: 14)
                    PhotoPrint(scene: .sunset, width: 160, height: 200, tilt: -1)
                    AITag(text: "Warmest light, lead").offset(y: 112)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 250)

                Text(model.hasPostedToday ? "Your evening, as a little sequel" : "Sunset walk with Bruno — as a 5-photo story")
                    .font(.fx(19, .bold)).foregroundStyle(FX.ink)
                Text("Other ways: a reel with today's song, a before/after, or just the sunset.")
                    .font(.fx(13)).foregroundStyle(FX.muted)

                HStack(spacing: 8) {
                    formatChip("rectangle.stack", "Story", on: true)
                    formatChip("film", "Reel")
                    formatChip("square.split.2x1", "Pair")
                    Spacer()
                    IconFace(systemName: "arrow.right", style: .primary, size: 44)
                }
            }
            .padding(16)
            .glass(28, tint: .white.opacity(0.4))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the post maker")
    }

    private func formatChip(_ icon: String, _ text: String, on: Bool = false) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 12, weight: .semibold))
            Text(text).font(.fx(12, .semibold))
        }
        .foregroundStyle(on ? .white : FX.ink)
        .padding(.horizontal, 10).padding(.vertical, 7)
        .background(on ? AnyShapeStyle(FX.violet) : AnyShapeStyle(Color.white.opacity(0.6)), in: Capsule())
    }

    // MARK: Already posted

    private var postedToday: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Posted today", trailing: "1 post · 14 hearts")
            HStack(spacing: 12) {
                Thumb(scene: .coffee, size: 56, radius: 14)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Morning coffee, first light").font(.fx(15, .semibold)).foregroundStyle(FX.ink)
                    Text("Seen by Meera, Mom and 9 others").font(.fx(12)).foregroundStyle(FX.muted)
                }
                Spacer()
                Image(systemName: "heart.fill").foregroundStyle(FX.pink)
            }
            .padding(12)
            .glass(20)
        }
    }

    // MARK: The rest of the day

    private var dayStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Your day so far")
            HStack(spacing: 10) {
                dayTile(icon: "bubble.left.and.bubble.right.fill", color: FX.violet, value: "12", label: "in Café")
                dayTile(icon: "sparkle", color: FX.coral, value: "2", label: "Twin replies")
                dayTile(icon: "calendar", color: FX.pink, value: "Sat", label: "Movie night")
            }
            Button { model.tab = .chats } label: {
                HStack(spacing: 10) {
                    AISpark(size: 22)
                    Text("Twin told Mom you'll be home by 8. Check it?")
                        .font(.fx(13, .medium)).foregroundStyle(FX.aiText)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(FX.muted)
                }
                .padding(12)
                .glass(18, tint: FX.peach.opacity(0.18))
            }
            .buttonStyle(.plain)
        }
    }

    private func dayTile(icon: String, color: Color, value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.system(size: 14, weight: .bold)).foregroundStyle(color)
            Text(value).font(.fx(20, .bold)).foregroundStyle(FX.ink)
            Text(label).font(.fx(11, .medium)).foregroundStyle(FX.muted).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .glass(18)
    }
}
