import SwiftUI

struct OceanSpinRootView: View {
    @EnvironmentObject private var OceanSpinStore: OceanSpinLocalStore
    @State private var OceanSpinLaunchStage = 0
    @State private var OceanSpinLaunchProgress = 0.0
    @State private var OceanSpinLaunchDestinationState: OceanSpinLaunchDestination?
    @State private var OceanSpinDidStartLaunch = false
    @State private var OceanSpinToast: String?

    var body: some View {
        ZStack {
            OceanSpinOceanBackground()

            if let destination = OceanSpinLaunchDestinationState {
                switch destination {
                case .native:
                    OceanSpinNativeContent
                case .web(let url):
                    OceanSpinGateWebContainer(url: url) {
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            OceanSpinLaunchDestinationState = .native
                        }
                    }
                    .transition(.opacity)
                case .offline:
                    OceanSpinSplashView(stage: OceanSpinLaunchStage, progress: OceanSpinLaunchProgress, isOffline: true)
                        .transition(.opacity)
                }
            } else {
                OceanSpinSplashView(stage: OceanSpinLaunchStage, progress: OceanSpinLaunchProgress)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: OceanSpinLaunchDestinationState)
        .overlay(alignment: .bottom) {
            if case .native = OceanSpinLaunchDestinationState, let OceanSpinToast {
                OceanSpinToastView(text: OceanSpinToast)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .foregroundStyle(OceanSpinTheme.foam)
        .tint(OceanSpinTheme.cyan)
        .preferredColorScheme(.dark)
        .task { await OceanSpinRunLaunchGate() }
    }

    @ViewBuilder
    private var OceanSpinNativeContent: some View {
        if !OceanSpinStore.isAuthenticated {
            OceanSpinLoginView(OceanSpinShowToast: OceanSpinShowToast)
                .transition(.opacity)
        } else if OceanSpinStore.onboardingCompleted {
            OceanSpinAppShell(OceanSpinShowToast: OceanSpinShowToast)
                .transition(.opacity)
        } else {
            OceanSpinOnboardingView()
                .transition(.opacity)
        }
    }

    private func OceanSpinRunLaunchGate() async {
        guard !OceanSpinDidStartLaunch else { return }
        OceanSpinDidStartLaunch = true

        async let splash: Void = OceanSpinRunSplashSequence()
        async let gate = OceanSpinRemoteGate.OceanSpinResolveDestination()
        let destination = await gate
        _ = await splash

        withAnimation {
            OceanSpinLaunchDestinationState = destination
        }
    }

    private func OceanSpinRunSplashSequence() async {
        for step in 0...24 {
            await MainActor.run {
                OceanSpinLaunchProgress = Double(step) / 24.0
                OceanSpinLaunchStage = min(2, step / 8)
            }
            try? await Task.sleep(nanoseconds: 58_000_000)
        }
        try? await Task.sleep(nanoseconds: 260_000_000)
    }

    private func OceanSpinShowToast(_ text: String) {
        withAnimation { OceanSpinToast = text }
        Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            await MainActor.run {
                withAnimation {
                    if OceanSpinToast == text { OceanSpinToast = nil }
                }
            }
        }
    }
}
