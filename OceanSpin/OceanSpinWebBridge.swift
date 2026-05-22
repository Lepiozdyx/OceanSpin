import SwiftUI
import UIKit
import WebKit

final class OceanSpinWebNavigationController: ObservableObject {
    @Published var OceanSpinCanGoBack = false
    @Published var OceanSpinCanGoForward = false

    private weak var OceanSpinWebView: WKWebView?

    func OceanSpinAttach(_ OceanSpinWebView: WKWebView) {
        self.OceanSpinWebView = OceanSpinWebView
        OceanSpinUpdateState()
    }

    func OceanSpinUpdateState() {
        OceanSpinCanGoBack = OceanSpinWebView?.canGoBack ?? false
        OceanSpinCanGoForward = OceanSpinWebView?.canGoForward ?? false
    }

    func OceanSpinGoBack() {
        guard let OceanSpinWebView, OceanSpinWebView.canGoBack else { return }
        OceanSpinWebView.goBack()
        OceanSpinUpdateStateSoon()
    }

    func OceanSpinGoForward() {
        guard let OceanSpinWebView, OceanSpinWebView.canGoForward else { return }
        OceanSpinWebView.goForward()
        OceanSpinUpdateStateSoon()
    }

    private func OceanSpinUpdateStateSoon() {
        OceanSpinUpdateState()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.OceanSpinUpdateState()
        }
    }
}

struct OceanSpinGateWebContainer: View {
    let OceanSpinURL: URL
    let OceanSpinOnBlockedResponse: () -> Void
    @State private var OceanSpinIsWebViewVisible = false
    @StateObject private var OceanSpinNavigationController = OceanSpinWebNavigationController()

    init(url: URL, onBlockedResponse: @escaping () -> Void) {
        self.OceanSpinURL = url
        self.OceanSpinOnBlockedResponse = onBlockedResponse
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            OceanSpinGateWebView(url: OceanSpinURL, onReady: {
                OceanSpinIsWebViewVisible = true
            }, onBlockedResponse: OceanSpinOnBlockedResponse, onWebViewReady: { OceanSpinWebView in
                OceanSpinNavigationController.OceanSpinAttach(OceanSpinWebView)
            }, onNavigationStateChange: { OceanSpinCanGoBack, OceanSpinCanGoForward in
                OceanSpinNavigationController.OceanSpinCanGoBack = OceanSpinCanGoBack
                OceanSpinNavigationController.OceanSpinCanGoForward = OceanSpinCanGoForward
            })
            .background(Color.black)
            .opacity(OceanSpinIsWebViewVisible ? 1 : 0)

            OceanSpinWebNavigationOverlay(
                OceanSpinCanGoBack: OceanSpinNavigationController.OceanSpinCanGoBack,
                OceanSpinCanGoForward: OceanSpinNavigationController.OceanSpinCanGoForward,
                OceanSpinGoBack: OceanSpinNavigationController.OceanSpinGoBack,
                OceanSpinGoForward: OceanSpinNavigationController.OceanSpinGoForward
            )
            .opacity(OceanSpinIsWebViewVisible ? 1 : 0)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            OceanSpinOrientationController.current = UIDevice.current.userInterfaceIdiom == .pad ? .all : .allButUpsideDown
        }
        .onDisappear {
            OceanSpinOrientationController.current = .portrait
        }
    }
}

struct OceanSpinGateWebView: UIViewRepresentable {
    let url: URL
    let onReady: () -> Void
    let onBlockedResponse: () -> Void
    let onWebViewReady: (WKWebView) -> Void
    let onNavigationStateChange: (Bool, Bool) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            onReady: onReady,
            onBlockedResponse: onBlockedResponse,
            onNavigationStateChange: onNavigationStateChange
        )
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsAirPlayForMediaPlayback = true
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = true
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.customUserAgent = OceanSpinWebUserAgent.OceanSpinSafariLike
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .automatic
        context.coordinator.webView = webView
        onWebViewReady(webView)
        webView.load(OceanSpinWebUserAgent.OceanSpinSafariRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        let onReady: () -> Void
        let onBlockedResponse: () -> Void
        let onNavigationStateChange: (Bool, Bool) -> Void
        weak var webView: WKWebView?

        init(
            onReady: @escaping () -> Void,
            onBlockedResponse: @escaping () -> Void,
            onNavigationStateChange: @escaping (Bool, Bool) -> Void
        ) {
            self.onReady = onReady
            self.onBlockedResponse = onBlockedResponse
            self.onNavigationStateChange = onNavigationStateChange
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            if navigationAction.targetFrame == nil, ["http", "https"].contains(url.scheme?.lowercased()) {
                webView.load(navigationAction.request)
                decisionHandler(.cancel)
                return
            }

            if let scheme = url.scheme?.lowercased(), !["http", "https", "about"].contains(scheme) {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
                return
            }

            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            OceanSpinUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            OceanSpinUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            OceanSpinUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            OceanSpinUpdateNavigationState(webView)
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
            if navigationResponse.isForMainFrame,
               let response = navigationResponse.response as? HTTPURLResponse,
               (400...599).contains(response.statusCode) {
                decisionHandler(.cancel)
                DispatchQueue.main.async { [onBlockedResponse] in
                    onBlockedResponse()
                }
                return
            }

            if navigationResponse.isForMainFrame {
                DispatchQueue.main.async { [onReady] in
                    onReady()
                }
            }

            decisionHandler(.allow)
        }

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let requestURL = navigationAction.request.url {
                webView.load(OceanSpinWebUserAgent.OceanSpinSafariRequest(url: requestURL))
            } else {
                webView.load(navigationAction.request)
            }
            return nil
        }

        func webViewDidClose(_ webView: WKWebView) {
            self.webView?.goBack()
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptAlertPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping () -> Void
        ) {
            OceanSpinPresentWebDialog(
                title: webView.url?.host ?? "Message",
                message: message,
                actions: [UIAlertAction(title: "OK", style: .default) { _ in completionHandler() }],
                fallback: completionHandler
            )
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptConfirmPanelWithMessage message: String,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (Bool) -> Void
        ) {
            OceanSpinPresentWebDialog(
                title: webView.url?.host ?? "Confirm",
                message: message,
                actions: [
                    UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) },
                    UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) }
                ],
                fallback: { completionHandler(false) }
            )
        }

        func webView(
            _ webView: WKWebView,
            runJavaScriptTextInputPanelWithPrompt prompt: String,
            defaultText: String?,
            initiatedByFrame frame: WKFrameInfo,
            completionHandler: @escaping (String?) -> Void
        ) {
            let alert = UIAlertController(title: webView.url?.host ?? "Input", message: prompt, preferredStyle: .alert)
            alert.addTextField { textField in
                textField.text = defaultText
            }
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(nil) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                completionHandler(alert.textFields?.first?.text)
            })

            OceanSpinPresentAlertController(alert, fallback: { completionHandler(nil) })
        }

        func webView(
            _ webView: WKWebView,
            requestMediaCapturePermissionFor origin: WKSecurityOrigin,
            initiatedByFrame frame: WKFrameInfo,
            type: WKMediaCaptureType,
            decisionHandler: @escaping (WKPermissionDecision) -> Void
        ) {
            decisionHandler(.prompt)
        }

        private func OceanSpinUpdateNavigationState(_ webView: WKWebView) {
            DispatchQueue.main.async { [onNavigationStateChange] in
                onNavigationStateChange(webView.canGoBack, webView.canGoForward)
            }
        }

        private func OceanSpinPresentWebDialog(
            title: String,
            message: String,
            actions: [UIAlertAction],
            fallback: @escaping () -> Void
        ) {
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            actions.forEach(alert.addAction)
            OceanSpinPresentAlertController(alert, fallback: fallback)
        }

        private func OceanSpinPresentAlertController(_ alert: UIAlertController, fallback: @escaping () -> Void) {
            DispatchQueue.main.async {
                guard let presenter = UIApplication.shared.OceanSpinTopMostViewController() else {
                    fallback()
                    return
                }

                if presenter.presentedViewController == nil {
                    presenter.present(alert, animated: true)
                } else {
                    fallback()
                }
            }
        }
    }
}

struct OceanSpinWebNavigationOverlay: View {
    var OceanSpinCanGoBack: Bool
    var OceanSpinCanGoForward: Bool
    var OceanSpinGoBack: () -> Void
    var OceanSpinGoForward: () -> Void

    var body: some View {
        VStack {
            Spacer()
            HStack(spacing: 10) {
                OceanSpinNavButton(direction: .left, enabled: OceanSpinCanGoBack, action: OceanSpinGoBack)
                OceanSpinNavButton(direction: .right, enabled: OceanSpinCanGoForward, action: OceanSpinGoForward)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 52)
            .padding(.horizontal, 14)
            .background(Color.black.opacity(0.92))
        }
        .allowsHitTesting(OceanSpinCanGoBack || OceanSpinCanGoForward)
    }

    private func OceanSpinNavButton(direction: OceanSpinWebArrowDirection, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            OceanSpinWebArrow(direction: direction, color: enabled ? Color.white : Color.white.opacity(0.28))
                .frame(width: 13, height: 13)
                .frame(width: 32, height: 32)
                .background(Color.white.opacity(enabled ? 0.14 : 0.06), in: Circle())
                .contentShape(Circle())
        }
        .disabled(!enabled)
        .buttonStyle(.plain)
    }
}

private enum OceanSpinWebArrowDirection {
    case left
    case right
}

private struct OceanSpinWebArrow: View {
    var direction: OceanSpinWebArrowDirection
    var color: Color

    var body: some View {
        OceanSpinGlyph(kind: .arrow, color: color, lineWidth: 3)
            .rotationEffect(.degrees(direction == .left ? 180 : 0))
    }
}

private enum OceanSpinWebUserAgent {
    static var OceanSpinSafariLike: String {
        let osVersion = UIDevice.current.systemVersion.replacingOccurrences(of: ".", with: "_")
        let majorVersion = UIDevice.current.systemVersion.split(separator: ".").first.map(String.init) ?? "18"
        return "Mozilla/5.0 (iPhone; CPU iPhone OS \(osVersion) like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/\(majorVersion).0 Mobile/15E148 Safari/604.1"
    }

    static func OceanSpinSafariRequest(url: URL) -> URLRequest {
        var request = URLRequest(url: url, timeoutInterval: 30)
        request.setValue(OceanSpinSafariLike, forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue(Locale.preferredLanguages.prefix(3).joined(separator: ","), forHTTPHeaderField: "Accept-Language")
        return request
    }
}

private extension UIApplication {
    func OceanSpinTopMostViewController(
        base: UIViewController? = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }?
            .rootViewController
    ) -> UIViewController? {
        if let navigationController = base as? UINavigationController {
            return OceanSpinTopMostViewController(base: navigationController.visibleViewController)
        }

        if let tabBarController = base as? UITabBarController {
            return OceanSpinTopMostViewController(base: tabBarController.selectedViewController)
        }

        if let presented = base?.presentedViewController {
            return OceanSpinTopMostViewController(base: presented)
        }

        return base
    }
}
