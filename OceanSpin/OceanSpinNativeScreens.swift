import SwiftUI

struct OceanSpinLoginView: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    @State private var OceanSpinLogin = ""
    @State private var OceanSpinPassword = ""
    @State private var OceanSpinError = ""
    var OceanSpinShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                Spacer(minLength: 56)

                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 76)

                OceanSpinHeaderBlock(
                    title: "Welcome back",
                    subtitle: "Ocean Spin Casino: Booking",
                    detail: "Sign in to plan casino visits, keep arrival details organized and manage service notes."
                )

                VStack(spacing: 14) {
                    TextField("Username", text: $OceanSpinLogin)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .OceanSpinInputStyle()

                    SecureField("Password", text: $OceanSpinPassword)
                        .OceanSpinInputStyle()

                    if !OceanSpinError.isEmpty {
                        Text(OceanSpinError)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(OceanSpinTheme.warning)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    Button("Sign In") {
                        OceanSpinHaptics.OceanSpinTap()
                        if OceanSpinStore.OceanSpinAuthenticate(login: OceanSpinLogin, password: OceanSpinPassword) {
                            OceanSpinError = ""
                            OceanSpinShowToast("Signed in")
                        } else {
                            OceanSpinError = "Incorrect username or password."
                            OceanSpinHaptics.OceanSpinWarning()
                        }
                    }
                    .buttonStyle(OceanSpinPrimaryButtonStyle())
                }
                .padding(18)
                .OceanSpinPanel()
            }
            .padding(18)
        }
        .scrollIndicators(.hidden)
    }
}

struct OceanSpinOnboardingView: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    OceanSpinHeaderBlock(
                        title: "Plan the visit",
                        subtitle: "Quick orientation",
                        detail: "Ocean Spin Booking is built around reservations, arrival readiness, service notes and profile preferences."
                    )

                    ForEach(OceanSpinStore.OceanSpinLearningSteps) { OceanSpinStep in
                        OceanSpinLearningRow(step: OceanSpinStep) {
                            OceanSpinStore.OceanSpinToggleLearningStep(OceanSpinStep)
                        }
                    }

                    Button("Finish Setup") {
                        OceanSpinStore.OceanSpinCompleteOnboarding()
                    }
                    .buttonStyle(OceanSpinPrimaryButtonStyle())
                    .padding(.top, 8)
                }
                .padding(18)
            }
        }
    }
}

struct OceanSpinAppShell: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    @State private var OceanSpinSelectedTab: OceanSpinNavigationTab = .dashboard
    var OceanSpinShowToast: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $OceanSpinSelectedTab) {
                OceanSpinDashboardScreen(OceanSpinShowToast: OceanSpinShowToast)
                    .tag(OceanSpinNavigationTab.dashboard)
                OceanSpinBookingScreen(OceanSpinShowToast: OceanSpinShowToast)
                    .tag(OceanSpinNavigationTab.reserve)
                OceanSpinPlansScreen(OceanSpinShowToast: OceanSpinShowToast)
                    .tag(OceanSpinNavigationTab.schedule)
                OceanSpinProfileScreen(OceanSpinShowToast: OceanSpinShowToast)
                    .tag(OceanSpinNavigationTab.profile)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            OceanSpinTabBar(OceanSpinSelectedTab: $OceanSpinSelectedTab)
        }
    }
}

struct OceanSpinDashboardScreen: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    var OceanSpinShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                OceanSpinHeaderBlock(
                    title: "Today",
                    subtitle: "Visit control center",
                    detail: "Track the next reservation, readiness tasks and open service notes from one utility dashboard."
                )

                if let reservation = OceanSpinStore.OceanSpinNextReservation {
                    OceanSpinNextReservationCard(reservation: reservation) {
                        OceanSpinStore.OceanSpinMarkReady(reservation)
                        OceanSpinShowToast("Reservation marked ready")
                    }
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(OceanSpinStore.OceanSpinInsights) { OceanSpinInsight in
                        OceanSpinInsightTile(insight: OceanSpinInsight)
                    }
                }

                OceanSpinSectionTitle("Booking areas")
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        OceanSpinAreaImageCard(imageName: "OceanSpinTableArea", title: "Blue Deck Tables", detail: "Reserved table access with seating notes prepared before arrival.")
                        OceanSpinAreaImageCard(imageName: "OceanSpinLoungeArea", title: "Wave Lounge", detail: "Comfortable floor planning for relaxed visits and preferred seating.")
                        OceanSpinAreaImageCard(imageName: "OceanSpinDiningArea", title: "Aqua Room", detail: "Dining reservations coordinated with the rest of the visit plan.")
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)

                OceanSpinSectionTitle("Arrival checklist")
                VStack(spacing: 10) {
                    OceanSpinChecklistRow(title: "Confirm guest count", detail: "Avoid lobby changes at arrival.", complete: true)
                    OceanSpinChecklistRow(title: "Review seating preference", detail: OceanSpinStore.OceanSpinProfileState.visitPreference.seating, complete: true)
                    OceanSpinChecklistRow(title: "Resolve open requests", detail: "\(OceanSpinStore.OceanSpinServiceRequests.filter { $0.status != .resolved }.count) remaining", complete: false)
                }
            }
            .padding(18)
        }
        .scrollIndicators(.hidden)
    }
}

struct OceanSpinBookingScreen: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    @State private var OceanSpinDraft = OceanSpinBookingDraft()
    @State private var OceanSpinSavedReference = ""
    var OceanSpinShowToast: (String) -> Void

    private let OceanSpinSeatOptions = ["Flexible", "Quiet edge seat", "Near host desk", "High visibility"]
    private let OceanSpinSpendOptions = ["Under $100", "$100-$250", "$250-$500", "$500+"]
    private let OceanSpinAccessOptions = ["None", "Step-free route", "Low-noise area", "Close parking"]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                OceanSpinHeaderBlock(
                    title: "Book",
                    subtitle: "Reservation builder",
                    detail: "Create a practical visit plan with area, timing, guest count, seating and preparation notes."
                )

                VStack(alignment: .leading, spacing: 14) {
                    OceanSpinSectionTitle("Visit type")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(OceanSpinReservationKind.allCases) { OceanSpinKind in
                            OceanSpinChoiceTile(title: OceanSpinKind.rawValue, glyph: OceanSpinKind.OceanSpinGlyph, isSelected: OceanSpinDraft.kind == OceanSpinKind) {
                                OceanSpinDraft.kind = OceanSpinKind
                                OceanSpinDraft.area = OceanSpinKind.OceanSpinDefaultArea
                            }
                        }
                    }
                }
                .padding(16)
                .OceanSpinPanel()

                VStack(alignment: .leading, spacing: 14) {
                    OceanSpinSectionTitle("Details")
                    DatePicker("Date and time", selection: $OceanSpinDraft.date, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    Stepper("Guests: \(OceanSpinDraft.guests)", value: $OceanSpinDraft.guests, in: 1...8)
                    TextField("Area", text: $OceanSpinDraft.area)
                        .OceanSpinInputStyle()
                    OceanSpinOptionPicker(title: "Seating", selection: $OceanSpinDraft.seatingPreference, options: OceanSpinSeatOptions)
                    OceanSpinOptionPicker(title: "Spend range", selection: $OceanSpinDraft.spendRange, options: OceanSpinSpendOptions)
                    OceanSpinOptionPicker(title: "Accessibility", selection: $OceanSpinDraft.accessibilityNote, options: OceanSpinAccessOptions)
                    TextField("Notes for staff", text: $OceanSpinDraft.notes, axis: .vertical)
                        .lineLimit(3...5)
                        .OceanSpinInputStyle()
                }
                .padding(16)
                .OceanSpinPanel()

                Button("Create Reservation") {
                    let reservation = OceanSpinStore.OceanSpinCreateReservation(from: OceanSpinDraft)
                    OceanSpinSavedReference = reservation.reference
                    OceanSpinShowToast("Reservation created")
                    OceanSpinDraft = OceanSpinBookingDraft()
                }
                .buttonStyle(OceanSpinPrimaryButtonStyle())

                if !OceanSpinSavedReference.isEmpty {
                    Text("Confirmation \(OceanSpinSavedReference)")
                        .font(.system(size: 13, weight: .black))
                        .foregroundStyle(OceanSpinTheme.cyan)
                }
            }
            .padding(18)
        }
        .scrollIndicators(.hidden)
    }
}

struct OceanSpinPlansScreen: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    @State private var OceanSpinRequestTitle = ""
    @State private var OceanSpinRequestDetail = ""
    @State private var OceanSpinPriority = "Normal"
    var OceanSpinShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                OceanSpinHeaderBlock(
                    title: "Plans",
                    subtitle: "Reservations and requests",
                    detail: "Review upcoming visits, update arrival state and add operational notes for the venue team."
                )

                ForEach(OceanSpinStore.OceanSpinReservations) { OceanSpinReservation in
                    OceanSpinReservationCard(reservation: OceanSpinReservation, onReady: {
                        OceanSpinStore.OceanSpinMarkReady(OceanSpinReservation)
                        OceanSpinShowToast("Marked ready")
                    }, onCheckIn: {
                        OceanSpinStore.OceanSpinCheckIn(OceanSpinReservation)
                        OceanSpinShowToast("Checked in")
                    }, onComplete: {
                        OceanSpinStore.OceanSpinCompleteReservation(OceanSpinReservation)
                        OceanSpinShowToast("Visit completed")
                    }, onCancel: {
                        OceanSpinStore.OceanSpinCancelReservation(OceanSpinReservation)
                        OceanSpinShowToast("Reservation cancelled")
                    })
                }

                VStack(alignment: .leading, spacing: 12) {
                    OceanSpinSectionTitle("Service note")
                    TextField("Title", text: $OceanSpinRequestTitle)
                        .OceanSpinInputStyle()
                    TextField("Details", text: $OceanSpinRequestDetail, axis: .vertical)
                        .lineLimit(2...4)
                        .OceanSpinInputStyle()
                    OceanSpinOptionPicker(title: "Priority", selection: $OceanSpinPriority, options: ["Low", "Normal", "High"])
                    Button("Add Note") {
                        OceanSpinStore.OceanSpinAddServiceRequest(title: OceanSpinRequestTitle, detail: OceanSpinRequestDetail, priority: OceanSpinPriority)
                        OceanSpinRequestTitle = ""
                        OceanSpinRequestDetail = ""
                        OceanSpinShowToast("Service note added")
                    }
                    .buttonStyle(OceanSpinSecondaryButtonStyle())
                }
                .padding(16)
                .OceanSpinPanel()

                ForEach(OceanSpinStore.OceanSpinServiceRequests) { OceanSpinRequest in
                    OceanSpinServiceRequestRow(request: OceanSpinRequest) {
                        OceanSpinStore.OceanSpinResolveServiceRequest(OceanSpinRequest)
                        OceanSpinShowToast("Request resolved")
                    }
                }
            }
            .padding(18)
        }
        .scrollIndicators(.hidden)
    }
}

struct OceanSpinProfileScreen: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    @State private var OceanSpinName = ""
    @State private var OceanSpinEmail = ""
    @State private var OceanSpinPhone = ""
    @State private var OceanSpinPreference = OceanSpinVisitPreference()
    var OceanSpinShowToast: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                OceanSpinHeaderBlock(
                    title: "Profile",
                    subtitle: OceanSpinStore.OceanSpinProfileState.name,
                    detail: "Keep preferences current so every booking starts with useful arrival and seating context."
                )

                VStack(spacing: 12) {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().fill(OceanSpinTheme.cyan.opacity(0.18))
                            Text("JD")
                                .font(.system(size: 24, weight: .black))
                                .foregroundStyle(OceanSpinTheme.cyan)
                        }
                        .frame(width: 72, height: 72)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(OceanSpinStore.OceanSpinProfileState.name)
                                .font(.system(size: 22, weight: .black))
                            Text("Planning readiness \(OceanSpinStore.OceanSpinProfileState.planningScore)%")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(OceanSpinTheme.muted)
                        }
                        Spacer()
                    }

                    ProgressView(value: Double(OceanSpinStore.OceanSpinProfileState.planningScore), total: 100)
                        .tint(OceanSpinTheme.cyan)
                }
                .padding(16)
                .OceanSpinPanel()

                VStack(alignment: .leading, spacing: 12) {
                    OceanSpinSectionTitle("Contact and preferences")
                    TextField("Name", text: $OceanSpinName)
                        .OceanSpinInputStyle()
                    TextField("Email", text: $OceanSpinEmail)
                        .textInputAutocapitalization(.never)
                        .OceanSpinInputStyle()
                    TextField("Phone", text: $OceanSpinPhone)
                        .OceanSpinInputStyle()
                    TextField("Preferred area", text: $OceanSpinPreference.preferredArea)
                        .OceanSpinInputStyle()
                    TextField("Seating", text: $OceanSpinPreference.seating)
                        .OceanSpinInputStyle()
                    TextField("Arrival window", text: $OceanSpinPreference.arrivalWindow)
                        .OceanSpinInputStyle()
                    TextField("Accessibility", text: $OceanSpinPreference.accessibility)
                        .OceanSpinInputStyle()

                    Button("Save Profile") {
                        OceanSpinStore.OceanSpinUpdateProfile(name: OceanSpinName, email: OceanSpinEmail, phone: OceanSpinPhone, preference: OceanSpinPreference)
                        OceanSpinShowToast("Profile updated")
                    }
                    .buttonStyle(OceanSpinPrimaryButtonStyle())
                }
                .padding(16)
                .OceanSpinPanel()

                OceanSpinSectionTitle("Learning")
                ForEach(OceanSpinStore.OceanSpinLearningSteps) { OceanSpinStep in
                    OceanSpinLearningRow(step: OceanSpinStep) {
                        OceanSpinStore.OceanSpinToggleLearningStep(OceanSpinStep)
                    }
                }

                Button("Sign Out") {
                    OceanSpinStore.OceanSpinSignOut()
                }
                .buttonStyle(OceanSpinSecondaryButtonStyle())
            }
            .padding(18)
        }
        .scrollIndicators(.hidden)
        .onAppear {
            let profile = OceanSpinStore.OceanSpinProfileState
            OceanSpinName = profile.name
            OceanSpinEmail = profile.email
            OceanSpinPhone = profile.phone
            OceanSpinPreference = profile.visitPreference
        }
    }
}

struct OceanSpinNextReservationCard: View {
    var reservation: OceanSpinReservation
    var onReady: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                OceanSpinGlyph(kind: reservation.kind.OceanSpinGlyph, color: OceanSpinTheme.cyan)
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 4) {
                    Text(reservation.kind.rawValue)
                        .font(.system(size: 21, weight: .black))
                    Text(reservation.date.OceanSpinVisitDate)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(OceanSpinTheme.muted)
                }
                Spacer()
                OceanSpinStatusPill(reservation.status.rawValue, color: OceanSpinStatusColor(reservation.status))
            }

            Text("\(reservation.area) • \(reservation.guests) guests • \(reservation.reference)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(OceanSpinTheme.foam)

            Button("Mark Ready") {
                onReady()
            }
            .buttonStyle(OceanSpinSecondaryButtonStyle())
        }
        .padding(16)
        .OceanSpinPanel()
    }
}

struct OceanSpinReservationCard: View {
    var reservation: OceanSpinReservation
    var onReady: () -> Void
    var onCheckIn: () -> Void
    var onComplete: () -> Void
    var onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                OceanSpinGlyph(kind: reservation.kind.OceanSpinGlyph, color: OceanSpinTheme.cyan)
                    .frame(width: 30, height: 30)
                VStack(alignment: .leading, spacing: 3) {
                    Text(reservation.kind.rawValue)
                        .font(.system(size: 18, weight: .black))
                    Text(reservation.reference)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(OceanSpinTheme.muted)
                }
                Spacer()
                OceanSpinStatusPill(reservation.status.rawValue, color: OceanSpinStatusColor(reservation.status))
            }

            Text("\(reservation.date.OceanSpinVisitDate)\n\(reservation.area), \(reservation.guests) guests\n\(reservation.seatingPreference) • \(reservation.accessibilityNote)")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(OceanSpinTheme.muted)
                .lineSpacing(3)

            if !reservation.notes.isEmpty {
                Text(reservation.notes)
                    .font(.system(size: 13))
                    .foregroundStyle(OceanSpinTheme.foam.opacity(0.86))
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            }

            HStack(spacing: 8) {
                OceanSpinSmallAction(title: "Ready", action: onReady)
                OceanSpinSmallAction(title: "Arrived", action: onCheckIn)
                OceanSpinSmallAction(title: "Done", action: onComplete)
                OceanSpinSmallAction(title: "Cancel", action: onCancel)
            }
        }
        .padding(16)
        .OceanSpinPanel()
    }
}

struct OceanSpinInsightTile: View {
    var insight: OceanSpinInsight

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            OceanSpinGlyph(kind: insight.glyph, color: OceanSpinTheme.cyan)
                .frame(width: 24, height: 24)
            Text(insight.value)
                .font(.system(size: 28, weight: .black))
            Text(insight.label)
                .font(.system(size: 13, weight: .black))
            Text(insight.detail)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(OceanSpinTheme.muted)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .OceanSpinPanel(cornerRadius: 14)
    }
}

struct OceanSpinAreaImageCard: View {
    var imageName: String
    var title: String
    var detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 230, height: 116)
                .clipped()
                .overlay(alignment: .topTrailing) {
                    OceanSpinGlyph(kind: .wave, color: OceanSpinTheme.cyan, lineWidth: 1.6)
                        .frame(width: 24, height: 24)
                        .padding(9)
                }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .black))
                Text(detail)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(OceanSpinTheme.muted)
                    .lineLimit(2)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .frame(width: 230)
        .background(OceanSpinTheme.panel.opacity(0.94), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(OceanSpinTheme.line))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct OceanSpinChecklistRow: View {
    var title: String
    var detail: String
    var complete: Bool

    var body: some View {
        HStack(spacing: 12) {
            OceanSpinGlyph(kind: complete ? .check : .clock, color: complete ? OceanSpinTheme.success : OceanSpinTheme.warning)
                .frame(width: 22, height: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .black))
                Text(detail)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(OceanSpinTheme.muted)
            }
            Spacer()
        }
        .padding(13)
        .OceanSpinPanel(cornerRadius: 14)
    }
}

struct OceanSpinChoiceTile: View {
    var title: String
    var glyph: OceanSpinGlyphKind
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                OceanSpinGlyph(kind: glyph, color: isSelected ? OceanSpinTheme.midnight : OceanSpinTheme.cyan)
                    .frame(width: 26, height: 26)
                Text(title)
                    .font(.system(size: 13, weight: .black))
                    .lineLimit(2)
                    .minimumScaleFactor(0.76)
            }
            .foregroundStyle(isSelected ? OceanSpinTheme.midnight : OceanSpinTheme.foam)
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
            .padding(12)
            .background(isSelected ? OceanSpinTheme.cyan : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? Color.white.opacity(0.32) : OceanSpinTheme.line))
        }
        .buttonStyle(.plain)
    }
}

struct OceanSpinOptionPicker: View {
    var title: String
    @Binding var selection: String
    var options: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .black))
                .foregroundStyle(OceanSpinTheme.muted)
            Picker(title, selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(OceanSpinTheme.line))
        }
    }
}

struct OceanSpinLearningRow: View {
    var step: OceanSpinLearningStep
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                OceanSpinGlyph(kind: step.isCompleted ? .check : .learn, color: step.isCompleted ? OceanSpinTheme.success : OceanSpinTheme.cyan)
                    .frame(width: 25, height: 25)
                VStack(alignment: .leading, spacing: 4) {
                    Text(step.title)
                        .font(.system(size: 15, weight: .black))
                    Text(step.detail)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(OceanSpinTheme.muted)
                        .lineSpacing(2)
                }
                Spacer()
            }
            .padding(14)
            .OceanSpinPanel(cornerRadius: 14)
        }
        .buttonStyle(.plain)
    }
}

struct OceanSpinServiceRequestRow: View {
    var request: OceanSpinServiceRequest
    var onResolve: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            OceanSpinGlyph(kind: .note, color: OceanSpinTheme.sand)
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 5) {
                Text(request.title)
                    .font(.system(size: 15, weight: .black))
                Text(request.detail)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(OceanSpinTheme.muted)
                Text("\(request.priority) • \(request.status.rawValue)")
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(OceanSpinTheme.cyan)
            }
            Spacer()
            if request.status != .resolved {
                Button("Resolve", action: onResolve)
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(OceanSpinTheme.midnight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(OceanSpinTheme.cyan, in: Capsule())
            }
        }
        .padding(14)
        .OceanSpinPanel(cornerRadius: 14)
    }
}

struct OceanSpinSmallAction: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(.system(size: 11, weight: .black))
            .foregroundStyle(OceanSpinTheme.foam)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(Color.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(OceanSpinTheme.line))
    }
}

private func OceanSpinStatusColor(_ status: OceanSpinReservationStatus) -> Color {
    switch status {
    case .draft: OceanSpinTheme.muted
    case .confirmed: OceanSpinTheme.cyan
    case .ready: OceanSpinTheme.sand
    case .checkedIn: OceanSpinTheme.success
    case .completed: OceanSpinTheme.success.opacity(0.78)
    case .cancelled: OceanSpinTheme.warning
    }
}

private extension View {
    func OceanSpinInputStyle() -> some View {
        self
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(OceanSpinTheme.foam)
            .padding(14)
            .background(Color.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(OceanSpinTheme.line, lineWidth: 0.8))
    }
}
