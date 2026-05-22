import SwiftUI
import UIKit

@main
struct OceanSpinApp: App {
    @UIApplicationDelegateAdaptor(OceanSpinAppDelegate.self) private var appDelegate
    @StateObject private var OceanSpinStore = OceanSpinLocalStore()

    var body: some Scene {
        WindowGroup {
            OceanSpinRootView()
                .environmentObject(OceanSpinStore)
        }
    }
}

@MainActor
final class OceanSpinAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        OceanSpinOrientationController.current
    }
}

@MainActor
enum OceanSpinOrientationController {
    static var current: UIInterfaceOrientationMask = .portrait {
        didSet {
            OceanSpinRefreshSupportedInterfaceOrientations()
        }
    }

    private static func OceanSpinRefreshSupportedInterfaceOrientations() {
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }

        for scene in windowScenes {
            for window in scene.windows {
                OceanSpinUpdateSupportedInterfaceOrientations(from: window.rootViewController)
            }

            if #available(iOS 16.0, *) {
                scene.requestGeometryUpdate(.iOS(interfaceOrientations: current))
            }
        }
    }

    private static func OceanSpinUpdateSupportedInterfaceOrientations(from viewController: UIViewController?) {
        viewController?.setNeedsUpdateOfSupportedInterfaceOrientations()

        if let navigationController = viewController as? UINavigationController {
            OceanSpinUpdateSupportedInterfaceOrientations(from: navigationController.visibleViewController)
        }

        if let tabBarController = viewController as? UITabBarController {
            OceanSpinUpdateSupportedInterfaceOrientations(from: tabBarController.selectedViewController)
        }

        if let presentedViewController = viewController?.presentedViewController {
            OceanSpinUpdateSupportedInterfaceOrientations(from: presentedViewController)
        }
    }
}
