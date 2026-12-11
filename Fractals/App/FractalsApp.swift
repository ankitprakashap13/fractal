import SwiftUI
import Observation

@main
struct FractalsApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .preferredColorScheme(.light)
                .tint(FX.violet)
        }
    }
}

enum MainTab: Hashable { case today, sky, chats, me }

/// Every pushed screen in the app.
enum Route: Hashable {
    case star(Person)
    case chat(Person)
    case groupRooms
    case board
    case availability
    case thread
    case newChat
    case groupChat
    case conclusion
    case groupPost
    case aiLab
    case askChat
}

@Observable
final class AppModel {
    var onboarded = false
    var tab: MainTab = .today
    var showCreate = false
    var showAsk = false
    var hasPostedToday = false
    var photosArrived = false
}

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if model.onboarded {
                MainView()
                    .transition(.opacity)
            } else {
                OnboardingFlow()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: model.onboarded)
    }
}

struct MainView: View {
    @Environment(AppModel.self) private var model
    @State private var todayPath: [Route] = []
    @State private var skyPath: [Route] = []
    @State private var chatsPath: [Route] = []
    @State private var mePath: [Route] = []

    private var tabBarVisible: Bool {
        switch model.tab {
        case .today: return todayPath.isEmpty
        case .sky: return skyPath.isEmpty
        case .chats: return chatsPath.isEmpty
        case .me: return mePath.isEmpty
        }
    }

    var body: some View {
        @Bindable var model = model
        ZStack(alignment: .bottom) {
            switch model.tab {
            case .today:
                NavigationStack(path: $todayPath) {
                    TodayView().routes()
                }
            case .sky:
                NavigationStack(path: $skyPath) {
                    SkyView().routes()
                }
            case .chats:
                NavigationStack(path: $chatsPath) {
                    ChatsView().routes()
                }
            case .me:
                NavigationStack(path: $mePath) {
                    MyStarView().routes()
                }
            }

            if tabBarVisible {
                FXTabBar(selected: $model.tab) { model.showCreate = true }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: tabBarVisible)
        .fullScreenCover(isPresented: $model.showCreate) {
            CreateFlow()
        }
        .sheet(isPresented: $model.showAsk) {
            NavigationStack { AskView().routes() }
                .presentationDragIndicator(.visible)
        }
    }
}

extension View {
    /// Attaches every route destination and hides the system nav bar (screens draw their own).
    func routes() -> some View {
        self
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                RouteDestination(route: route)
                    .toolbar(.hidden, for: .navigationBar)
            }
    }
}

struct RouteDestination: View {
    var route: Route

    var body: some View {
        switch route {
        case .star(let person): StarRoomsView(person: person)
        case .chat(let person): ChatRoomView(person: person)
        case .groupRooms: GroupRoomsView()
        case .board: TripBoardView()
        case .availability: AvailabilityView()
        case .thread: ThreadView()
        case .newChat: NewChatView()
        case .groupChat: GroupChatView()
        case .conclusion: ConclusionView()
        case .groupPost: GroupPostView()
        case .aiLab: AILabView()
        case .askChat: AskChatView()
        }
    }
}

/// Floating glass tab bar: Today · Sky · Create · Chats · My star.
struct FXTabBar: View {
    @Binding var selected: MainTab
    var onCreate: () -> Void

    var body: some View {
        HStack {
            item(.today, icon: "sun.max", filled: "sun.max.fill", label: "Today")
            item(.sky, icon: "sparkle", filled: "sparkle", label: "Sky")
            Button(action: onCreate) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 50, height: 50)
                    .background(FX.violet, in: Circle())
                    .shadow(color: FX.violet.opacity(0.4), radius: 8, y: 6)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Create")
            item(.chats, icon: "bubble.left", filled: "bubble.left.fill", label: "Chats")
            item(.me, icon: "circle.circle", filled: "circle.circle.fill", label: "Me")
        }
        .padding(.horizontal, 10)
        .frame(height: 66)
        .glass(33, tint: .white.opacity(0.5))
    }

    private func item(_ tab: MainTab, icon: String, filled: String, label: String) -> some View {
        let on = selected == tab
        return Button {
            selected = tab
        } label: {
            HStack(spacing: 6) {
                Image(systemName: on ? filled : icon).font(.system(size: 19, weight: .semibold))
                if on { Text(label).font(.fx(13, .semibold)) }
            }
            .foregroundStyle(on ? FX.ink : Color(hex: 0x7C7990))
            .padding(.horizontal, on ? 12 : 10).padding(.vertical, 9)
            .background {
                if on { Capsule().fill(FX.violet.opacity(0.12)) }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .animation(.snappy, value: on)
    }
}

/// Coral sparkle that opens Ask your AI, floating on main screens.
struct AIFab: View {
    @Environment(AppModel.self) private var model
    var body: some View {
        Button { model.showAsk = true } label: {
            AISpark(size: 38)
                .shadow(color: FX.coral.opacity(0.45), radius: 10, y: 6)
                .padding(7)
                .glass(26, tint: .white.opacity(0.6))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ask your AI")
    }
}
