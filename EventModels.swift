import SwiftUI

enum EventFilter: String, CaseIterable, Identifiable {
    case thisWeek, thisMonth, free, family
    var id: Self { self }

    var title: String {
        switch self {
        case .thisWeek:  "This week"
        case .thisMonth: "This month"
        case .free:      "Free"
        case .family:    "Family"
        }
    }
}

struct Attendee {
    let initials: String
    let color: Color
}

struct Event: Identifiable, Hashable {
    let id: String
    let title: String
    let category: String
    let venue: String
    let area: String
    let start: Date
    let end: Date
    let entry: String
    let about: String
    var goingCount: Int
    let capacity: Int?            // nil = unlimited
    let filters: Set<EventFilter>
    let isFeatured: Bool
    let colors: [Color]
    let symbol: String
    let imageName: String?        // add an image with this name to Assets to replace the placeholder
    let attendees: [Attendee]

    var isFull: Bool {
        guard let capacity else { return false }
        return goingCount >= capacity
    }

    var spotsLeft: Int? {
        guard let capacity else { return nil }
        return max(0, capacity - goingCount)
    }

    var address: String { "\(venue), \(area)" }

    static func == (lhs: Event, rhs: Event) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum EventRoute: Hashable {
    case detail(Event)
    case joined(Event)
}

// MARK: - Store

@MainActor
final class EventStore: ObservableObject {
    @Published private(set) var events: [Event] = Event.samples
    @Published private(set) var joined: Set<String> = []
    @Published private(set) var waitlisted: Set<String> = []

    var featured: Event? { events.first(where: \.isFeatured) }

    func events(for filter: EventFilter) -> [Event] {
        events.filter { $0.filters.contains(filter) }.sorted { $0.start < $1.start }
    }

    /// Always returns the latest copy (going count changes after joining).
    func latest(_ event: Event) -> Event {
        events.first { $0.id == event.id } ?? event
    }

    func isJoined(_ event: Event) -> Bool { joined.contains(event.id) }
    func isWaitlisted(_ event: Event) -> Bool { waitlisted.contains(event.id) }

    func join(_ event: Event) {
        guard !joined.contains(event.id),
              let i = events.firstIndex(where: { $0.id == event.id }),
              !events[i].isFull else { return }
        joined.insert(event.id)
        events[i].goingCount += 1
        // TODO: call your API here
    }

    func joinWaitlist(_ event: Event) {
        waitlisted.insert(event.id)
        // TODO: call your API here
    }
}

// MARK: - Sample data

private extension Date {
    static func bh(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        var c = DateComponents()
        c.year = 2026; c.month = month; c.day = day; c.hour = hour; c.minute = minute
        c.timeZone = .bahrain
        return Calendar(identifier: .gregorian).date(from: c)!
    }
}

extension Event {
    static let samples: [Event] = [
        Event(id: "heritage-night",
              title: "Heritage Night at the Fort",
              category: "Heritage event",
              venue: "Bahrain Fort", area: "Karbabad",
              start: .bh(11, 14, 18, 30), end: .bh(11, 14, 21),
              entry: "Free",
              about: "Traditional music, local food stalls and a guided night walk around the fort. A family-friendly evening for all ages.",
              goingCount: 48, capacity: nil,
              filters: [.thisWeek, .thisMonth, .free, .family],
              isFeatured: true,
              colors: [Color(hex: 0xD9B98C), Color(hex: 0x9C7A54)],
              symbol: "building.columns.fill",
              imageName: "heritage-fort",
              attendees: [.init(initials: "NA", color: Color(hex: 0xE5484D)),
                          .init(initials: "FH", color: Color(hex: 0xE58A2B)),
                          .init(initials: "MK", color: Color(hex: 0x0E7C7B)),
                          .init(initials: "AS", color: Color(hex: 0x17212B))]),

        Event(id: "beach-cleanup",
              title: "Community Beach Clean-up",
              category: "Volunteering",
              venue: "Amwaj Beach", area: "Amwaj Islands",
              start: .bh(11, 15, 7), end: .bh(11, 15, 10),
              entry: "Free",
              about: "Join neighbours for a morning clean-up of the beach. Gloves, bags and water are provided.",
              goingCount: 32, capacity: 80,
              filters: [.thisWeek, .thisMonth, .free, .family],
              isFeatured: false,
              colors: [Color(hex: 0x2BB3B1), Color(hex: 0x0E7C7B)],
              symbol: "water.waves",
              imageName: "beach-cleanup",
              attendees: [.init(initials: "SR", color: Color(hex: 0x0E7C7B)),
                          .init(initials: "HJ", color: Color(hex: 0xE58A2B))]),

        Event(id: "food-market",
              title: "Weekend Food Market",
              category: "Food",
              venue: "Muharraq Souq", area: "Muharraq",
              start: .bh(11, 18, 17), end: .bh(11, 18, 23),
              entry: "Free",
              about: "Street food, home bakers and live music in the old souq.",
              goingCount: 120, capacity: nil,
              filters: [.thisWeek, .thisMonth, .free, .family],
              isFeatured: false,
              colors: [Color(hex: 0x167A86), Color(hex: 0x0B4F57)],
              symbol: "fork.knife",
              imageName: "food-market",
              attendees: [.init(initials: "LA", color: Color(hex: 0xE5484D)),
                          .init(initials: "OB", color: Color(hex: 0x0E7C7B))]),

        Event(id: "pottery",
              title: "Pottery for Beginners",
              category: "Workshop",
              venue: "Clay Studio", area: "A'ali",
              start: .bh(11, 21, 16), end: .bh(11, 21, 18),
              entry: "BD 15",
              about: "A relaxed two-hour wheel class for complete beginners. All materials included.",
              goingCount: 12, capacity: 12,                     // full → shows the waitlist sheet
              filters: [.thisWeek, .thisMonth],
              isFeatured: false,
              colors: [Color(hex: 0xF2A65A), Color(hex: 0xD9762B)],
              symbol: "paintpalette.fill",
              imageName: "pottery",
              attendees: [.init(initials: "RM", color: Color(hex: 0xE58A2B))]),
    ]
}
