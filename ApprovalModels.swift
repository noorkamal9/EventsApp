import SwiftUI

enum ListingStatus: String, CaseIterable, Identifiable {
    case pending, approved, rejected
    var id: Self { self }

    var title: String {
        switch self {
        case .pending:  "Pending"
        case .approved: "Approved"
        case .rejected: "Rejected"
        }
    }

    var sectionTitle: String {
        switch self {
        case .pending:  "Waiting for review"
        case .approved: "Recently approved"
        case .rejected: "Recently rejected"
        }
    }

    var icon: String {
        switch self {
        case .pending:  "clock"
        case .approved: "checkmark.circle"
        case .rejected: "xmark.circle"
        }
    }

    var tint: Color {
        switch self {
        case .pending:  .warning
        case .approved: .success
        case .rejected: .danger
        }
    }
}

enum RejectionReason: String, CaseIterable, Identifiable {
    case unclearDescription = "Unclear description"
    case photos             = "Photos are missing or wrong"
    case priceOrSchedule    = "Missing price or schedule"
    case notSuitable        = "Not suitable for the app"
    var id: Self { self }

    /// Pre-filled message for the provider.
    var suggestion: String {
        switch self {
        case .unclearDescription: "Please explain what's included and who the activity is for."
        case .photos:             "Please upload real photos of the activity."
        case .priceOrSchedule:    "Please add the price and available days."
        case .notSuitable:        "This activity doesn't fit our guidelines."
        }
    }
}

struct ChecklistItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    var done: Bool
}

struct Listing: Identifiable, Hashable {
    let id: String
    let title: String
    let provider: String
    let area: String
    let category: String
    let summary: String
    let submitted: String
    let colors: [Color]
    let symbol: String
    var status: ListingStatus
    var checklist: [ChecklistItem]
    var rejectionReason: RejectionReason? = nil
    var rejectionNote: String? = nil

    static func == (lhs: Listing, rhs: Listing) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum ApprovalRoute: Hashable {
    case review(String)     // listing id
    case approved(String)
}

// MARK: - Store

@MainActor
final class ApprovalStore: ObservableObject {
    @Published private(set) var listings: [Listing] = Listing.samples

    /// Older items that aren't loaded in this list (so the stats match the design: 3 / 24 / 4).
    private let olderApproved = 22
    private let olderRejected = 3

    func listing(_ id: String) -> Listing? { listings.first { $0.id == id } }

    func listings(_ status: ListingStatus) -> [Listing] {
        listings.filter { $0.status == status }
    }

    func count(_ status: ListingStatus) -> Int {
        let loaded = listings(status).count
        switch status {
        case .pending:  return loaded
        case .approved: return loaded + olderApproved
        case .rejected: return loaded + olderRejected
        }
    }

    var nextPending: Listing? { listings(.pending).first }

    func approve(_ id: String, checklist: [ChecklistItem]) {
        guard let i = listings.firstIndex(where: { $0.id == id }) else { return }
        listings[i].checklist = checklist
        listings[i].status = .approved
        // TODO: call your API + notify provider
    }

    func reject(_ id: String, reason: RejectionReason, note: String) {
        guard let i = listings.firstIndex(where: { $0.id == id }) else { return }
        listings[i].status = .rejected
        listings[i].rejectionReason = reason
        listings[i].rejectionNote = note
        // TODO: call your API + send message to provider
    }
}

// MARK: - Sample data

extension Listing {
    private static func defaultChecklist(priceDone: Bool = false) -> [ChecklistItem] {
        [ChecklistItem(title: "Clear title and description", done: true),
         ChecklistItem(title: "Real photos of the activity", done: true),
         ChecklistItem(title: "Correct category and location", done: true),
         ChecklistItem(title: "Price and schedule included", done: priceDone)]
    }

    static let samples: [Listing] = [
        Listing(id: "walking-tour",
                title: "Heritage Walking Tour",
                provider: "Muharraq Tours", area: "Muharraq", category: "Heritage",
                summary: "A guided walk through old Muharraq houses and the pearling path, ending at the souq.",
                submitted: "Submitted 2h ago",
                colors: [Color(hex: 0xF0566A), Color(hex: 0xC9304A)],
                symbol: "figure.walk",
                status: .pending, checklist: defaultChecklist()),

        Listing(id: "kayak",
                title: "Kayak the Mangroves",
                provider: "Blue Bay Sports", area: "Tubli", category: "Outdoors",
                summary: "A two-hour guided kayak trip through Tubli Bay's mangroves. Beginners welcome.",
                submitted: "Submitted 5h ago",
                colors: [Color(hex: 0x2BB3B1), Color(hex: 0x0E7C7B)],
                symbol: "water.waves",
                status: .pending, checklist: defaultChecklist(priceDone: true)),

        Listing(id: "pottery-class",
                title: "Beginner Pottery Class",
                provider: "Clay Studio", area: "A'ali", category: "Workshop",
                summary: "Learn the basics of the wheel with a local potter. Clay and firing included.",
                submitted: "Submitted 1 day ago",
                colors: [Color(hex: 0xF2A65A), Color(hex: 0xD9762B)],
                symbol: "paintpalette.fill",
                status: .pending, checklist: defaultChecklist(priceDone: true)),

        Listing(id: "dhow",
                title: "Sunset Dhow Cruise",
                provider: "Pearl Coast", area: "Manama", category: "Outdoors",
                summary: "A 90-minute sunset cruise on a traditional dhow.",
                submitted: "Approved yesterday",
                colors: [Color(hex: 0x5B7FDB), Color(hex: 0x2F4FA8)],
                symbol: "sailboat.fill",
                status: .approved, checklist: defaultChecklist(priceDone: true)),

        Listing(id: "camping",
                title: "Desert Camping Night",
                provider: "Sakhir Adventures", area: "Sakhir", category: "Outdoors",
                summary: "Overnight camping with dinner and stargazing.",
                submitted: "Rejected 2 days ago",
                colors: [Color(hex: 0x9C7A54), Color(hex: 0x6B5034)],
                symbol: "tent.fill",
                status: .rejected, checklist: defaultChecklist(),
                rejectionReason: .photos, rejectionNote: RejectionReason.photos.suggestion),
    ]
}
