import Foundation

enum OceanSpinLaunchDestination: Equatable {
    case native
    case web(URL)
    case offline
}

enum OceanSpinGlyphKind: CaseIterable {
    case dashboard
    case reserve
    case schedule
    case profile
    case learn
    case table
    case lounge
    case dining
    case host
    case accessibility
    case clock
    case check
    case alert
    case arrow
    case wave
    case note
}

enum OceanSpinNavigationTab: String, CaseIterable {
    case dashboard = "Today"
    case reserve = "Book"
    case schedule = "Plans"
    case profile = "Profile"

    var OceanSpinGlyph: OceanSpinGlyphKind {
        switch self {
        case .dashboard: .dashboard
        case .reserve: .reserve
        case .schedule: .schedule
        case .profile: .profile
        }
    }
}

enum OceanSpinReservationKind: String, Codable, CaseIterable, Identifiable {
    case tableGames = "Table Games"
    case slotLounge = "Slot Lounge"
    case sportsbookSeat = "Sportsbook Seat"
    case dining = "Dining"
    case hostDesk = "Host Desk"

    var id: String { rawValue }

    var OceanSpinGlyph: OceanSpinGlyphKind {
        switch self {
        case .tableGames: .table
        case .slotLounge: .lounge
        case .sportsbookSeat: .dashboard
        case .dining: .dining
        case .hostDesk: .host
        }
    }

    var OceanSpinDefaultArea: String {
        switch self {
        case .tableGames: "Blue Deck Tables"
        case .slotLounge: "Wave Lounge"
        case .sportsbookSeat: "Harbor Sportsbook"
        case .dining: "Aqua Room"
        case .hostDesk: "Guest Services"
        }
    }
}

enum OceanSpinReservationStatus: String, Codable, CaseIterable {
    case draft = "Draft"
    case confirmed = "Confirmed"
    case ready = "Ready"
    case checkedIn = "Checked In"
    case completed = "Completed"
    case cancelled = "Cancelled"
}

struct OceanSpinReservation: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var reference: String
    var kind: OceanSpinReservationKind
    var date: Date
    var guests: Int
    var area: String
    var seatingPreference: String
    var spendRange: String
    var accessibilityNote: String
    var notes: String
    var status: OceanSpinReservationStatus
    var createdAt: Date = Date()
}

enum OceanSpinServiceStatus: String, Codable, CaseIterable {
    case open = "Open"
    case assigned = "Assigned"
    case resolved = "Resolved"
}

struct OceanSpinServiceRequest: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var detail: String
    var priority: String
    var status: OceanSpinServiceStatus
    var createdAt: Date = Date()
}

struct OceanSpinLearningStep: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var detail: String
    var isCompleted: Bool
}

struct OceanSpinVisitPreference: Codable, Equatable {
    var preferredArea = "Wave Lounge"
    var seating = "Quiet edge seat"
    var arrivalWindow = "Evening"
    var accessibility = "None"
}

struct OceanSpinProfile: Codable, Equatable {
    var name = "John Doe"
    var email = "john.doe@example.com"
    var phone = "+1 555 0184"
    var visitPreference = OceanSpinVisitPreference()
    var completedVisits = 8
    var activeReservations = 2
    var serviceRequests = 3
    var planningScore = 76
}

struct OceanSpinInsight: Identifiable, Equatable {
    var id = UUID()
    var label: String
    var value: String
    var detail: String
    var glyph: OceanSpinGlyphKind
}

struct OceanSpinBookingDraft: Equatable {
    var kind: OceanSpinReservationKind = .slotLounge
    var date: Date = Calendar.current.date(byAdding: .hour, value: 4, to: Date()) ?? Date()
    var guests: Int = 2
    var area: String = OceanSpinReservationKind.slotLounge.OceanSpinDefaultArea
    var seatingPreference: String = "Flexible"
    var spendRange: String = "$100-$250"
    var accessibilityNote: String = "None"
    var notes: String = ""
}
