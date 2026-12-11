import SwiftUI

// MARK: - Models (sample data only in this version)

struct Person: Identifiable, Hashable {
    let id: String
    let name: String
    let color: Color
    var note: String = ""
    var hasNewStatus = false
    var isAI = false
    var fading = false
}

struct Constellation: Identifiable, Hashable {
    let id: String
    let name: String
    let members: [Person]
    let dates: String
}

struct ChatPreview: Identifiable, Hashable {
    let id: String
    let person: Person
    let lastLine: String
    let time: String
    var unread = 0
    var twinReplied = false
    var isGroup = false
    var activity: CGFloat = 0.5
}

struct UpcomingEvent: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let month: String
    let day: String
    let color: Color
    let countdown: String
    let reasons: [String]
}

struct SuggestedPhoto: Identifiable, Hashable {
    let id: String
    let scene: PhotoKind
    let note: String
}

// MARK: - Sample content

enum Sample {
    static let me = Person(id: "me", name: "Ankit", color: FX.gold)
    static let meera = Person(id: "meera", name: "Meera", color: FX.pink, note: "Close friend · Goa trip, Café", hasNewStatus: true)
    static let rohan = Person(id: "rohan", name: "Rohan", color: FX.blue, hasNewStatus: true)
    static let aisha = Person(id: "aisha", name: "Aisha", color: FX.teal)
    static let kabir = Person(id: "kabir", name: "Kabir", color: Color(hex: 0xFFB86B))
    static let mom = Person(id: "mom", name: "Mom", color: FX.lilac, hasNewStatus: true)
    static let dev = Person(id: "dev", name: "Dev", color: Color(hex: 0xC7C4D6), fading: true)
    static let chefRavi = Person(id: "ravi", name: "Chef Ravi", color: FX.coral, isAI: true)

    static let goaTrip = Constellation(
        id: "goa", name: "Goa trip",
        members: [meera, rohan, aisha, kabir, dev, me],
        dates: "14–18 Jan"
    )

    static let todaysPhotos: [SuggestedPhoto] = [
        .init(id: "p1", scene: .sunset, note: "Warmest light, lead"),
        .init(id: "p2", scene: .park, note: "Adds green"),
        .init(id: "p3", scene: .dog, note: "Adds a smile"),
        .init(id: "p4", scene: .city, note: "Skip? similar"),
        .init(id: "p5", scene: .coffee, note: "Nice ender"),
    ]

    static let rollAlternatives: [PhotoKind] = [.beach, .coffee, .park, .dog]

    static let chats: [ChatPreview] = [
        .init(id: "cafe", person: Person(id: "cafe", name: "Café", color: FX.peach), lastLine: "Kabir: who's in for Saturday?", time: "10:42", unread: 12, isGroup: true, activity: 0.85),
        .init(id: "mom", person: mom, lastLine: "Yes, home by 8 for dinner", time: "09:15", twinReplied: true, activity: 1.0),
        .init(id: "aisha", person: aisha, lastLine: "Sent 3 photos", time: "09:02", unread: 3, activity: 0.6),
        .init(id: "ravi", person: chefRavi, lastLine: "Try the coconut curry tonight", time: "Mon", activity: 0.55),
        .init(id: "rohan", person: rohan, lastLine: "Booking the villa by Sunday", time: "Mon", activity: 0.45),
        .init(id: "dev", person: dev, lastLine: "See you at the match", time: "3 wk", activity: 0.4),
    ]

    static let upcoming: [UpcomingEvent] = [
        .init(id: "movie", title: "Café movie night", detail: "PVR Forum · movie to vote on", month: "SAT", day: "12", color: FX.orange, countdown: "22h", reasons: ["Soonest", "5 going"]),
        .init(id: "bday", title: "Meera's birthday", detail: "3 friends planning a surprise", month: "SUN", day: "13", color: FX.pink, countdown: "2d", reasons: ["You wished last year", "3 planning"]),
        .init(id: "goa", title: "Goa trip", detail: "Villa #2 · book by Sunday", month: "JAN", day: "14", color: FX.violet, countdown: "34d", reasons: ["Most talked · 42 new"]),
    ]
}
