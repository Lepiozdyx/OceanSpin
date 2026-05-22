import SwiftUI

final class OceanSpinLocalStore: ObservableObject {
    private enum OceanSpinKeys {
        static let authenticated = "oceanspin_authenticated_v2"
        static let onboarding = "oceanspin_booking_education_v2"
        static let reservations = "oceanspin_reservations_v2"
        static let profile = "oceanspin_profile_v2"
        static let requests = "oceanspin_service_requests_v2"
        static let learning = "oceanspin_learning_v2"
    }

    private enum OceanSpinTestAccess {
        static let login = "demo"
        static let password = "ocean2026"
    }

    @Published var isAuthenticated: Bool {
        didSet { UserDefaults.standard.set(isAuthenticated, forKey: OceanSpinKeys.authenticated) }
    }

    @Published var onboardingCompleted: Bool {
        didSet { UserDefaults.standard.set(onboardingCompleted, forKey: OceanSpinKeys.onboarding) }
    }

    @Published var OceanSpinReservations: [OceanSpinReservation] {
        didSet { OceanSpinPersist(OceanSpinReservations, key: OceanSpinKeys.reservations) }
    }

    @Published var OceanSpinProfileState: OceanSpinProfile {
        didSet { OceanSpinPersist(OceanSpinProfileState, key: OceanSpinKeys.profile) }
    }

    @Published var OceanSpinServiceRequests: [OceanSpinServiceRequest] {
        didSet { OceanSpinPersist(OceanSpinServiceRequests, key: OceanSpinKeys.requests) }
    }

    @Published var OceanSpinLearningSteps: [OceanSpinLearningStep] {
        didSet { OceanSpinPersist(OceanSpinLearningSteps, key: OceanSpinKeys.learning) }
    }

    init() {
        isAuthenticated = UserDefaults.standard.bool(forKey: OceanSpinKeys.authenticated)
        onboardingCompleted = UserDefaults.standard.bool(forKey: OceanSpinKeys.onboarding)
        OceanSpinReservations = Self.OceanSpinRestore([OceanSpinReservation].self, key: OceanSpinKeys.reservations) ?? Self.OceanSpinStarterReservations
        OceanSpinProfileState = Self.OceanSpinRestore(OceanSpinProfile.self, key: OceanSpinKeys.profile) ?? OceanSpinProfile()
        OceanSpinServiceRequests = Self.OceanSpinRestore([OceanSpinServiceRequest].self, key: OceanSpinKeys.requests) ?? Self.OceanSpinStarterRequests
        OceanSpinLearningSteps = Self.OceanSpinRestore([OceanSpinLearningStep].self, key: OceanSpinKeys.learning) ?? Self.OceanSpinStarterLearning
        OceanSpinRefreshProfileCounters()
    }

    func OceanSpinAuthenticate(login: String, password: String) -> Bool {
        let cleanLogin = login.OceanSpinTrimmed.lowercased()
        guard cleanLogin == OceanSpinTestAccess.login,
              password == OceanSpinTestAccess.password else {
            return false
        }

        isAuthenticated = true
        return true
    }

    func OceanSpinSignOut() {
        isAuthenticated = false
    }

    func OceanSpinCompleteOnboarding() {
        onboardingCompleted = true
        OceanSpinLearningSteps = OceanSpinLearningSteps.map {
            var step = $0
            step.isCompleted = true
            return step
        }
    }

    func OceanSpinCreateReservation(from draft: OceanSpinBookingDraft) -> OceanSpinReservation {
        let reservation = OceanSpinReservation(
            reference: Self.OceanSpinMakeReference(kind: draft.kind),
            kind: draft.kind,
            date: draft.date,
            guests: draft.guests,
            area: draft.area.OceanSpinTrimmed.isEmpty ? draft.kind.OceanSpinDefaultArea : draft.area.OceanSpinTrimmed,
            seatingPreference: draft.seatingPreference,
            spendRange: draft.spendRange,
            accessibilityNote: draft.accessibilityNote,
            notes: draft.notes.OceanSpinTrimmed,
            status: .confirmed
        )
        OceanSpinReservations.insert(reservation, at: 0)
        OceanSpinRefreshProfileCounters()
        return reservation
    }

    func OceanSpinCancelReservation(_ reservation: OceanSpinReservation) {
        OceanSpinUpdateReservation(reservation, status: .cancelled)
    }

    func OceanSpinMarkReady(_ reservation: OceanSpinReservation) {
        OceanSpinUpdateReservation(reservation, status: .ready)
    }

    func OceanSpinCheckIn(_ reservation: OceanSpinReservation) {
        OceanSpinUpdateReservation(reservation, status: .checkedIn)
    }

    func OceanSpinCompleteReservation(_ reservation: OceanSpinReservation) {
        OceanSpinUpdateReservation(reservation, status: .completed)
    }

    func OceanSpinAddServiceRequest(title: String, detail: String, priority: String) {
        let request = OceanSpinServiceRequest(
            title: title.OceanSpinTrimmed.isEmpty ? "Visit note" : title.OceanSpinTrimmed,
            detail: detail.OceanSpinTrimmed.isEmpty ? "No extra details provided." : detail.OceanSpinTrimmed,
            priority: priority,
            status: .open
        )
        OceanSpinServiceRequests.insert(request, at: 0)
        OceanSpinRefreshProfileCounters()
    }

    func OceanSpinResolveServiceRequest(_ request: OceanSpinServiceRequest) {
        guard let index = OceanSpinServiceRequests.firstIndex(where: { $0.id == request.id }) else { return }
        OceanSpinServiceRequests[index].status = .resolved
        OceanSpinRefreshProfileCounters()
    }

    func OceanSpinUpdateProfile(name: String, email: String, phone: String, preference: OceanSpinVisitPreference) {
        OceanSpinProfileState.name = name.OceanSpinTrimmed.isEmpty ? OceanSpinProfileState.name : name.OceanSpinTrimmed
        OceanSpinProfileState.email = email.OceanSpinTrimmed
        OceanSpinProfileState.phone = phone.OceanSpinTrimmed
        OceanSpinProfileState.visitPreference = preference
    }

    func OceanSpinToggleLearningStep(_ step: OceanSpinLearningStep) {
        guard let index = OceanSpinLearningSteps.firstIndex(where: { $0.id == step.id }) else { return }
        OceanSpinLearningSteps[index].isCompleted.toggle()
        onboardingCompleted = OceanSpinLearningSteps.allSatisfy(\.isCompleted)
    }

    var OceanSpinUpcomingReservations: [OceanSpinReservation] {
        OceanSpinReservations
            .filter { ![.cancelled, .completed].contains($0.status) }
            .sorted { $0.date < $1.date }
    }

    var OceanSpinNextReservation: OceanSpinReservation? {
        OceanSpinUpcomingReservations.first
    }

    var OceanSpinInsights: [OceanSpinInsight] {
        [
            OceanSpinInsight(label: "Confirmed", value: "\(OceanSpinUpcomingReservations.filter { $0.status == .confirmed || $0.status == .ready }.count)", detail: "Active visit plans", glyph: .schedule),
            OceanSpinInsight(label: "Completed", value: "\(OceanSpinReservations.filter { $0.status == .completed }.count)", detail: "Past arrivals", glyph: .check),
            OceanSpinInsight(label: "Requests", value: "\(OceanSpinServiceRequests.filter { $0.status != .resolved }.count)", detail: "Open service notes", glyph: .note),
            OceanSpinInsight(label: "Readiness", value: "\(OceanSpinProfileState.planningScore)%", detail: "Profile completeness", glyph: .dashboard)
        ]
    }

    private func OceanSpinUpdateReservation(_ reservation: OceanSpinReservation, status: OceanSpinReservationStatus) {
        guard let index = OceanSpinReservations.firstIndex(where: { $0.id == reservation.id }) else { return }
        OceanSpinReservations[index].status = status
        OceanSpinRefreshProfileCounters()
    }

    private func OceanSpinRefreshProfileCounters() {
        OceanSpinProfileState.activeReservations = OceanSpinUpcomingReservations.count
        OceanSpinProfileState.completedVisits = max(8, OceanSpinReservations.filter { $0.status == .completed }.count + 8)
        OceanSpinProfileState.serviceRequests = OceanSpinServiceRequests.count
        let completedLearning = OceanSpinLearningSteps.filter(\.isCompleted).count
        let profileFields = [
            OceanSpinProfileState.name,
            OceanSpinProfileState.email,
            OceanSpinProfileState.phone,
            OceanSpinProfileState.visitPreference.preferredArea,
            OceanSpinProfileState.visitPreference.seating
        ].filter { !$0.OceanSpinTrimmed.isEmpty }.count
        OceanSpinProfileState.planningScore = min(100, 42 + profileFields * 7 + completedLearning * 5)
    }

    private func OceanSpinPersist<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private static func OceanSpinRestore<T: Decodable>(_ type: T.Type, key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private static func OceanSpinMakeReference(kind: OceanSpinReservationKind) -> String {
        let cleanKind = kind.rawValue.uppercased().filter { $0.isLetter }.prefix(3)
        let suffix = UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(6).uppercased()
        return "OSP-\(cleanKind)-\(suffix)"
    }

    private static var OceanSpinStarterReservations: [OceanSpinReservation] {
        let calendar = Calendar.current
        return [
            OceanSpinReservation(
                reference: "OSP-SLO-A91C2F",
                kind: .slotLounge,
                date: calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
                guests: 2,
                area: "Wave Lounge",
                seatingPreference: "Quiet edge seat",
                spendRange: "$100-$250",
                accessibilityNote: "None",
                notes: "Prefer a lower-noise area near guest services.",
                status: .confirmed
            ),
            OceanSpinReservation(
                reference: "OSP-DIN-42B7Q1",
                kind: .dining,
                date: calendar.date(byAdding: .day, value: 4, to: Date()) ?? Date(),
                guests: 4,
                area: "Aqua Room",
                seatingPreference: "Booth",
                spendRange: "$250-$500",
                accessibilityNote: "Step-free route",
                notes: "Dinner before main floor arrival.",
                status: .ready
            )
        ]
    }

    private static var OceanSpinStarterRequests: [OceanSpinServiceRequest] {
        [
            OceanSpinServiceRequest(title: "Arrival note", detail: "Guest prefers text confirmation before arrival.", priority: "Normal", status: .assigned),
            OceanSpinServiceRequest(title: "Seating preference", detail: "Keep away from the main entrance when possible.", priority: "Low", status: .open)
        ]
    }

    private static var OceanSpinStarterLearning: [OceanSpinLearningStep] {
        [
            OceanSpinLearningStep(title: "Choose the visit type", detail: "Start from the Book tab and select the area that matches the reason for the visit.", isCompleted: false),
            OceanSpinLearningStep(title: "Confirm arrival details", detail: "Set guests, timing, seating, accessibility and spend range before saving.", isCompleted: false),
            OceanSpinLearningStep(title: "Manage the plan", detail: "Use Plans to mark a reservation ready, checked in, completed or cancelled.", isCompleted: false),
            OceanSpinLearningStep(title: "Add service notes", detail: "Attach host or accessibility requests so staff can prepare ahead of time.", isCompleted: false)
        ]
    }
}
