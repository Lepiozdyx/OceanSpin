import SwiftUI
import UIKit

struct OceanSpinGlyph: View {
    var kind: OceanSpinGlyphKind
    var color: Color = OceanSpinTheme.cyan
    var lineWidth: CGFloat = 1.65

    var body: some View {
        Canvas { OceanSpinContext, OceanSpinSize in
            let OceanSpinRect = CGRect(origin: .zero, size: OceanSpinSize).insetBy(dx: lineWidth, dy: lineWidth)
            var OceanSpinPath = Path()

            switch kind {
            case .dashboard:
                OceanSpinPath.addRoundedRect(in: CGRect(x: OceanSpinRect.minX, y: OceanSpinRect.minY, width: OceanSpinRect.width * 0.42, height: OceanSpinRect.height * 0.42), cornerSize: CGSize(width: 5, height: 5))
                OceanSpinPath.addRoundedRect(in: CGRect(x: OceanSpinRect.midX + 3, y: OceanSpinRect.minY, width: OceanSpinRect.width * 0.38, height: OceanSpinRect.height * 0.62), cornerSize: CGSize(width: 5, height: 5))
                OceanSpinPath.addRoundedRect(in: CGRect(x: OceanSpinRect.minX, y: OceanSpinRect.midY + 3, width: OceanSpinRect.width * 0.42, height: OceanSpinRect.height * 0.38), cornerSize: CGSize(width: 5, height: 5))
            case .reserve:
                OceanSpinPath.addRoundedRect(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.12, dy: OceanSpinRect.height * 0.12), cornerSize: CGSize(width: 7, height: 7))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.22, y: OceanSpinRect.minY + OceanSpinRect.height * 0.38))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.22, y: OceanSpinRect.minY + OceanSpinRect.height * 0.38))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.20))
            case .schedule:
                OceanSpinPath.addRoundedRect(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.12, dy: OceanSpinRect.height * 0.15), cornerSize: CGSize(width: 7, height: 7))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.24, y: OceanSpinRect.minY + OceanSpinRect.height * 0.42))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.24, y: OceanSpinRect.minY + OceanSpinRect.height * 0.42))
                OceanSpinPath.addEllipse(in: CGRect(x: OceanSpinRect.minX + OceanSpinRect.width * 0.30, y: OceanSpinRect.midY + 2, width: 4, height: 4))
                OceanSpinPath.addEllipse(in: CGRect(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.36, y: OceanSpinRect.midY + 2, width: 4, height: 4))
            case .profile:
                OceanSpinPath.addEllipse(in: CGRect(x: OceanSpinRect.midX - OceanSpinRect.width * 0.16, y: OceanSpinRect.minY + OceanSpinRect.height * 0.18, width: OceanSpinRect.width * 0.32, height: OceanSpinRect.height * 0.32))
                OceanSpinPath.addArc(center: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.10), radius: OceanSpinRect.width * 0.30, startAngle: .degrees(205), endAngle: .degrees(335), clockwise: false)
            case .learn:
                OceanSpinPath.addRoundedRect(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.18, dy: OceanSpinRect.height * 0.12), cornerSize: CGSize(width: 5, height: 5))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.30, y: OceanSpinRect.minY + OceanSpinRect.height * 0.34))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.30, y: OceanSpinRect.minY + OceanSpinRect.height * 0.34))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.30, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.24, y: OceanSpinRect.midY))
            case .table:
                OceanSpinPath.addRoundedRect(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.12, dy: OceanSpinRect.height * 0.24), cornerSize: CGSize(width: 7, height: 7))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.24, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.22))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.18, y: OceanSpinRect.maxY))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.24, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.22))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.18, y: OceanSpinRect.maxY))
            case .lounge:
                OceanSpinPath.addRoundedRect(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.10, dy: OceanSpinRect.height * 0.30), cornerSize: CGSize(width: 8, height: 8))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.18, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.22))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.18, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.22))
            case .dining:
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.30, y: OceanSpinRect.minY + OceanSpinRect.height * 0.12))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.30, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.12))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.34, y: OceanSpinRect.minY + OceanSpinRect.height * 0.12))
                OceanSpinPath.addCurve(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.34, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.12), control1: CGPoint(x: OceanSpinRect.maxX, y: OceanSpinRect.midY), control2: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.64, y: OceanSpinRect.midY))
            case .host:
                OceanSpinPath.addEllipse(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.20, dy: OceanSpinRect.height * 0.20))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.minY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.maxY))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX, y: OceanSpinRect.midY))
            case .accessibility:
                OceanSpinPath.addEllipse(in: CGRect(x: OceanSpinRect.midX - 4, y: OceanSpinRect.minY + 2, width: 8, height: 8))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.minY + 14))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.maxY - 6))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + 6, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - 6, y: OceanSpinRect.midY))
            case .clock:
                OceanSpinPath.addEllipse(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.10, dy: OceanSpinRect.height * 0.10))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.minY + OceanSpinRect.height * 0.28))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.28, y: OceanSpinRect.midY))
            case .check:
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.24, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.43, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.28))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.20, y: OceanSpinRect.minY + OceanSpinRect.height * 0.28))
            case .alert:
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.minY + 2))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - 2, y: OceanSpinRect.maxY - 2))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.minX + 2, y: OceanSpinRect.maxY - 2))
                OceanSpinPath.closeSubpath()
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.midY - 4))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.midX, y: OceanSpinRect.midY + 5))
            case .arrow:
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.34, y: OceanSpinRect.minY + OceanSpinRect.height * 0.22))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.28, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.34, y: OceanSpinRect.maxY - OceanSpinRect.height * 0.22))
            case .wave:
                OceanSpinPath = OceanSpinWaveMark().path(in: OceanSpinRect)
            case .note:
                OceanSpinPath.addRoundedRect(in: OceanSpinRect.insetBy(dx: OceanSpinRect.width * 0.16, dy: OceanSpinRect.height * 0.10), cornerSize: CGSize(width: 5, height: 5))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.28, y: OceanSpinRect.minY + OceanSpinRect.height * 0.36))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.24, y: OceanSpinRect.minY + OceanSpinRect.height * 0.36))
                OceanSpinPath.move(to: CGPoint(x: OceanSpinRect.minX + OceanSpinRect.width * 0.28, y: OceanSpinRect.midY))
                OceanSpinPath.addLine(to: CGPoint(x: OceanSpinRect.maxX - OceanSpinRect.width * 0.34, y: OceanSpinRect.midY))
            }

            OceanSpinContext.stroke(OceanSpinPath, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct OceanSpinHeaderBlock: View {
    var title: String
    var subtitle: String
    var detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 58, height: 42)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 27, weight: .black))
                    Text(subtitle)
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(OceanSpinTheme.cyan)
                        .textCase(.uppercase)
                }
            }
            Text(detail)
                .font(.system(size: 14))
                .foregroundStyle(OceanSpinTheme.muted)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .OceanSpinPanel()
    }
}

struct OceanSpinSectionTitle: View {
    var title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .font(.system(size: 18, weight: .black))
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct OceanSpinStatusPill: View {
    var text: String
    var color: Color

    init(_ text: String, color: Color) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .black))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(color.opacity(0.14), in: Capsule())
            .overlay(Capsule().stroke(color.opacity(0.28), lineWidth: 0.8))
    }
}

struct OceanSpinPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .black))
            .foregroundStyle(OceanSpinTheme.midnight)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                LinearGradient(
                    colors: [
                        OceanSpinTheme.cyan.opacity(configuration.isPressed ? 0.72 : 1),
                        Color(red: 0.370, green: 0.850, blue: 0.960).opacity(configuration.isPressed ? 0.76 : 1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.30), lineWidth: 0.8))
    }
}

struct OceanSpinSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .black))
            .foregroundStyle(OceanSpinTheme.foam)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                configuration.isPressed ? OceanSpinTheme.slate.opacity(0.72) : OceanSpinTheme.panelRaised,
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(OceanSpinTheme.line, lineWidth: 0.8))
    }
}

struct OceanSpinIconButton: View {
    var glyph: OceanSpinGlyphKind
    var title: String
    var OceanSpinIsActive = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                OceanSpinGlyph(kind: glyph, color: OceanSpinIsActive ? OceanSpinTheme.midnight : OceanSpinTheme.foam.opacity(0.82), lineWidth: 1.65)
                    .frame(width: 23, height: 23)
                Text(title)
                    .font(.system(size: 10, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(OceanSpinIsActive ? OceanSpinTheme.midnight : OceanSpinTheme.foam.opacity(0.82))
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(
                OceanSpinIsActive ? OceanSpinTheme.cyan : Color.white.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(OceanSpinIsActive ? Color.white.opacity(0.36) : OceanSpinTheme.line, lineWidth: 0.8))
        }
        .buttonStyle(.plain)
    }
}

struct OceanSpinTabBar: View {
    @Binding var OceanSpinSelectedTab: OceanSpinNavigationTab

    var body: some View {
        HStack(spacing: 8) {
            ForEach(OceanSpinNavigationTab.allCases, id: \.self) { OceanSpinTab in
                OceanSpinIconButton(glyph: OceanSpinTab.OceanSpinGlyph, title: OceanSpinTab.rawValue, OceanSpinIsActive: OceanSpinSelectedTab == OceanSpinTab) {
                    OceanSpinHaptics.OceanSpinTap()
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                        OceanSpinSelectedTab = OceanSpinTab
                    }
                }
            }
        }
        .padding(8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(OceanSpinTheme.line))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
}

struct OceanSpinPanelModifier: ViewModifier {
    var OceanSpinCornerRadius: CGFloat

    init(cornerRadius: CGFloat) {
        self.OceanSpinCornerRadius = cornerRadius
    }

    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    colors: [OceanSpinTheme.panel.opacity(0.97), OceanSpinTheme.panelRaised.opacity(0.90)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: OceanSpinCornerRadius)
            )
            .overlay(RoundedRectangle(cornerRadius: OceanSpinCornerRadius).stroke(OceanSpinTheme.line, lineWidth: 0.8))
            .shadow(color: Color.black.opacity(0.16), radius: 14, y: 8)
    }
}

struct OceanSpinToastView: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .black))
            .foregroundStyle(OceanSpinTheme.midnight)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(OceanSpinTheme.cyan, in: Capsule())
            .shadow(color: .black.opacity(0.24), radius: 18, y: 10)
    }
}

extension View {
    func OceanSpinPanel(cornerRadius: CGFloat = 16) -> some View {
        modifier(OceanSpinPanelModifier(cornerRadius: cornerRadius))
    }
}

extension String {
    var OceanSpinTrimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension Date {
    var OceanSpinVisitDate: String {
        formatted(date: .abbreviated, time: .shortened)
    }
}

enum OceanSpinHaptics {
    static func OceanSpinTap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func OceanSpinSuccess() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func OceanSpinWarning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}
