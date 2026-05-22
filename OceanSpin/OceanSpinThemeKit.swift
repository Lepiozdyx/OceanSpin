import SwiftUI

enum OceanSpinTheme {
    static let midnight = Color(red: 0.025, green: 0.055, blue: 0.095)
    static let navy = Color(red: 0.045, green: 0.105, blue: 0.165)
    static let harbor = Color(red: 0.105, green: 0.205, blue: 0.315)
    static let slate = Color(red: 0.150, green: 0.255, blue: 0.365)
    static let cyan = Color(red: 0.250, green: 0.760, blue: 0.900)
    static let aqua = Color(red: 0.150, green: 0.580, blue: 0.690)
    static let sand = Color(red: 0.875, green: 0.680, blue: 0.320)
    static let foam = Color(red: 0.930, green: 0.965, blue: 0.985)
    static let muted = Color(red: 0.700, green: 0.790, blue: 0.875)
    static let panel = Color(red: 0.065, green: 0.130, blue: 0.205)
    static let panelRaised = Color(red: 0.095, green: 0.180, blue: 0.275)
    static let line = Color.white.opacity(0.12)
    static let accentLine = sand.opacity(0.48)
    static let success = Color(red: 0.350, green: 0.820, blue: 0.650)
    static let warning = Color(red: 0.950, green: 0.610, blue: 0.270)
}

struct OceanSpinOceanBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [OceanSpinTheme.midnight, OceanSpinTheme.navy, OceanSpinTheme.harbor],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            OceanSpinRouteGrid()
                .opacity(0.54)

            VStack(spacing: 28) {
                ForEach(0..<7, id: \.self) { OceanSpinIndex in
                    OceanSpinWaveMark()
                        .stroke(OceanSpinIndex.isMultiple(of: 2) ? OceanSpinTheme.cyan.opacity(0.08) : OceanSpinTheme.foam.opacity(0.055), lineWidth: 1.4)
                        .frame(width: 170 + CGFloat(OceanSpinIndex % 3) * 46, height: 18)
                        .frame(maxWidth: .infinity, alignment: OceanSpinIndex.isMultiple(of: 2) ? .leading : .trailing)
                        .padding(.horizontal, CGFloat(18 + OceanSpinIndex * 7))
                }
            }
            .rotationEffect(.degrees(-5))
        }
        .ignoresSafeArea()
    }
}

struct OceanSpinWaveMark: Shape {
    func path(in rect: CGRect) -> Path {
        var OceanSpinPath = Path()
        let OceanSpinStep = rect.width / 4
        OceanSpinPath.move(to: CGPoint(x: rect.minX, y: rect.midY))
        for OceanSpinIndex in 0..<4 {
            let OceanSpinStart = rect.minX + CGFloat(OceanSpinIndex) * OceanSpinStep
            OceanSpinPath.addCurve(
                to: CGPoint(x: OceanSpinStart + OceanSpinStep, y: rect.midY),
                control1: CGPoint(x: OceanSpinStart + OceanSpinStep * 0.30, y: rect.minY),
                control2: CGPoint(x: OceanSpinStart + OceanSpinStep * 0.70, y: rect.maxY)
            )
        }
        return OceanSpinPath
    }
}

struct OceanSpinRouteGrid: View {
    var body: some View {
        GeometryReader { OceanSpinProxy in
            Canvas { OceanSpinContext, OceanSpinSize in
                var OceanSpinPath = Path()
                let step: CGFloat = 42
                stride(from: CGFloat(0), through: OceanSpinSize.width, by: step).forEach { OceanSpinX in
                    OceanSpinPath.move(to: CGPoint(x: OceanSpinX, y: 0))
                    OceanSpinPath.addLine(to: CGPoint(x: OceanSpinX, y: OceanSpinSize.height))
                }
                stride(from: CGFloat(0), through: OceanSpinSize.height, by: step).forEach { OceanSpinY in
                    OceanSpinPath.move(to: CGPoint(x: 0, y: OceanSpinY))
                    OceanSpinPath.addLine(to: CGPoint(x: OceanSpinSize.width, y: OceanSpinY))
                }
                OceanSpinContext.stroke(OceanSpinPath, with: .color(Color.white.opacity(0.045)), lineWidth: 0.7)

                var route = Path()
                route.move(to: CGPoint(x: OceanSpinProxy.size.width * 0.10, y: OceanSpinProxy.size.height * 0.16))
                route.addCurve(
                    to: CGPoint(x: OceanSpinProxy.size.width * 0.86, y: OceanSpinProxy.size.height * 0.78),
                    control1: CGPoint(x: OceanSpinProxy.size.width * 0.28, y: OceanSpinProxy.size.height * 0.34),
                    control2: CGPoint(x: OceanSpinProxy.size.width * 0.66, y: OceanSpinProxy.size.height * 0.42)
                )
                OceanSpinContext.stroke(route, with: .color(OceanSpinTheme.cyan.opacity(0.14)), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [8, 12]))
            }
        }
        .ignoresSafeArea()
    }
}

struct OceanSpinSplashView: View {
    var stage: Int
    var progress: Double
    var isOffline = false

    private let OceanSpinLabels = ["Loading booking workspace", "Preparing visit planner", "Checking local schedule"]

    var body: some View {
        ZStack {
            OceanSpinOceanBackground()

            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 18) {
                    OceanSpinHarborBoard(progress: progress, stage: stage)
                        .frame(width: 270, height: 230)

                    VStack(spacing: 8) {
                        Text("Ocean Spin")
                            .font(.system(size: 34, weight: .black))
                            .foregroundStyle(OceanSpinTheme.foam)
                        Text("CASINO BOOKING")
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(1.4)
                            .foregroundStyle(OceanSpinTheme.cyan)
                        Text(isOffline ? "Offline planning tools are available." : OceanSpinLabels[min(stage, OceanSpinLabels.count - 1)])
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(OceanSpinTheme.muted)
                    }
                    .multilineTextAlignment(.center)
                }

                OceanSpinProgressDock(progress: progress)
                    .frame(maxWidth: 240)

                Spacer()
            }
            .padding(.horizontal, 28)
        }
    }
}

struct OceanSpinHarborBoard: View {
    var progress: Double
    var stage: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 102, height: 42)
                Spacer()
                Text("LIVE PLAN")
                    .font(.system(size: 10, weight: .black))
                    .foregroundStyle(OceanSpinTheme.sand)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 6)
                    .background(OceanSpinTheme.sand.opacity(0.12), in: Capsule())
            }

            ForEach(0..<3, id: \.self) { OceanSpinIndex in
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(OceanSpinIndex <= stage ? OceanSpinTheme.cyan : OceanSpinTheme.foam.opacity(0.18))
                        .frame(width: 8, height: 34)
                    VStack(alignment: .leading, spacing: 6) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(OceanSpinTheme.foam.opacity(OceanSpinIndex <= stage ? 0.86 : 0.28))
                            .frame(width: OceanSpinIndex == 1 ? 128 : 154, height: 7)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(OceanSpinTheme.muted.opacity(0.32))
                            .frame(width: OceanSpinIndex == 2 ? 88 : 112, height: 6)
                    }
                    Spacer()
                    Circle()
                        .stroke(OceanSpinIndex <= stage ? OceanSpinTheme.sand : OceanSpinTheme.line, lineWidth: 1.4)
                        .frame(width: 24, height: 24)
                        .overlay {
                            if OceanSpinIndex <= stage {
                                OceanSpinGlyph(kind: .check, color: OceanSpinTheme.sand, lineWidth: 1.7)
                                    .frame(width: 13, height: 13)
                            }
                        }
                }
                .padding(10)
                .background(OceanSpinTheme.panelRaised.opacity(0.68), in: RoundedRectangle(cornerRadius: 12))
            }

            GeometryReader { OceanSpinProxy in
                RoundedRectangle(cornerRadius: 3)
                    .fill(OceanSpinTheme.cyan)
                    .frame(width: max(8, OceanSpinProxy.size.width * progress), height: 4)
            }
            .frame(height: 4)
        }
        .padding(18)
        .background(
            LinearGradient(colors: [OceanSpinTheme.panelRaised, OceanSpinTheme.panel], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 24)
        )
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(OceanSpinTheme.accentLine, lineWidth: 0.8))
        .shadow(color: .black.opacity(0.26), radius: 24, y: 14)
    }
}

struct OceanSpinProgressDock: View {
    var progress: Double

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<18, id: \.self) { OceanSpinIndex in
                Capsule()
                    .fill(Double(OceanSpinIndex) / 18.0 <= progress ? OceanSpinTheme.cyan : OceanSpinTheme.foam.opacity(0.14))
                    .frame(height: OceanSpinIndex.isMultiple(of: 3) ? 18 : 12)
            }
        }
    }
}
