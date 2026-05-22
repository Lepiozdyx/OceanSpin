import Foundation
import Network
import UIKit
import WebKit

enum OceanSpinRemoteGate {
    static let OceanSpinCheckURL = URL(string: "https://oceanspinaks.biz/write/")!
    private static let OceanSpinTimeoutSeconds: TimeInterval = 6

    static func OceanSpinResolveDestination() async -> OceanSpinLaunchDestination {
        guard await OceanSpinHasNetworkConnection() else {
            return .offline
        }

        do {
            let response = try await OceanSpinFetchResponse()
            await OceanSpinSyncCookies(from: response)

            if (400...599).contains(response.statusCode) {
                return .native
            }

            return .web(OceanSpinCheckURL)
        } catch {
            let OceanSpinStillHasNetwork = await OceanSpinHasNetworkConnection()
            if OceanSpinIsOfflineError(error) || (OceanSpinIsTimeoutError(error) && !OceanSpinStillHasNetwork) {
                return .offline
            }
            return .native
        }
    }

    private static func OceanSpinFetchResponse() async throws -> HTTPURLResponse {
        try await withThrowingTaskGroup(of: HTTPURLResponse.self) { group in
            group.addTask {
                var OceanSpinRequest = URLRequest(
                    url: OceanSpinCheckURL,
                    cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
                    timeoutInterval: OceanSpinTimeoutSeconds
                )
                OceanSpinRequest.httpMethod = "GET"
                OceanSpinRequest.httpShouldHandleCookies = true
                OceanSpinRequest.setValue(OceanSpinNativeUserAgent, forHTTPHeaderField: "User-Agent")

                let OceanSpinSession = URLSession(configuration: OceanSpinGateSessionConfiguration, delegate: OceanSpinRedirectSessionDelegate(), delegateQueue: nil)
                let (_, response) = try await OceanSpinSession.data(for: OceanSpinRequest)
                guard let OceanSpinHTTPResponse = response as? HTTPURLResponse else {
                    throw URLError(.badServerResponse)
                }
                return OceanSpinHTTPResponse
            }

            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(OceanSpinTimeoutSeconds * 1_000_000_000))
                throw URLError(.timedOut)
            }

            guard let response = try await group.next() else {
                throw URLError(.unknown)
            }
            group.cancelAll()
            return response
        }
    }

    private static var OceanSpinGateSessionConfiguration: URLSessionConfiguration {
        let OceanSpinConfiguration = URLSessionConfiguration.default
        OceanSpinConfiguration.timeoutIntervalForRequest = OceanSpinTimeoutSeconds
        OceanSpinConfiguration.timeoutIntervalForResource = OceanSpinTimeoutSeconds
        OceanSpinConfiguration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        OceanSpinConfiguration.httpCookieStorage = .shared
        OceanSpinConfiguration.httpCookieAcceptPolicy = .always
        OceanSpinConfiguration.httpShouldSetCookies = true
        OceanSpinConfiguration.waitsForConnectivity = false
        OceanSpinConfiguration.httpAdditionalHeaders = [
            "User-Agent": OceanSpinNativeUserAgent,
            "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
            "Accept-Language": Locale.preferredLanguages.prefix(3).joined(separator: ",")
        ]
        return OceanSpinConfiguration
    }

    private static func OceanSpinIsOfflineError(_ error: Error) -> Bool {
        let OceanSpinNSError = error as NSError
        guard OceanSpinNSError.domain == NSURLErrorDomain else { return false }

        switch URLError.Code(rawValue: OceanSpinNSError.code) {
        case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost, .cannotConnectToHost:
            return true
        default:
            return false
        }
    }

    private static func OceanSpinIsTimeoutError(_ error: Error) -> Bool {
        let OceanSpinNSError = error as NSError
        return OceanSpinNSError.domain == NSURLErrorDomain && URLError.Code(rawValue: OceanSpinNSError.code) == .timedOut
    }

    private static func OceanSpinHasNetworkConnection() async -> Bool {
        await withCheckedContinuation { continuation in
            let OceanSpinMonitor = NWPathMonitor()
            let OceanSpinQueue = DispatchQueue(label: "OceanSpin.OceanSpinRemoteGate.NetworkPath")
            let OceanSpinState = OceanSpinContinuationState()

            OceanSpinMonitor.pathUpdateHandler = { path in
                if OceanSpinState.resumeOnce() {
                    OceanSpinMonitor.cancel()
                    continuation.resume(returning: path.status == .satisfied)
                }
            }

            OceanSpinMonitor.start(queue: OceanSpinQueue)

            OceanSpinQueue.asyncAfter(deadline: .now() + 1.5) {
                if OceanSpinState.resumeOnce() {
                    OceanSpinMonitor.cancel()
                    continuation.resume(returning: false)
                }
            }
        }
    }

    private final class OceanSpinContinuationState: @unchecked Sendable {
        private let OceanSpinLock = NSLock()
        private var OceanSpinDidResume = false

        func resumeOnce() -> Bool {
            OceanSpinLock.lock()
            defer { OceanSpinLock.unlock() }
            guard !OceanSpinDidResume else { return false }
            OceanSpinDidResume = true
            return true
        }
    }

    private static var OceanSpinNativeUserAgent: String {
        let OceanSpinAppName = Bundle.main.bundleIdentifier ?? "OceanSpin"
        let OceanSpinAppVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let OceanSpinCFNetworkVersion = Bundle(identifier: "com.apple.CFNetwork")?
            .infoDictionary?["CFBundleShortVersionString"] as? String ?? "1490.0.4"
        return "\(OceanSpinAppName)/\(OceanSpinAppVersion) CFNetwork/\(OceanSpinCFNetworkVersion) Darwin/\(OceanSpinDarwinVersion)"
    }

    private static var OceanSpinDarwinVersion: String {
        var OceanSpinSystemInfo = utsname()
        uname(&OceanSpinSystemInfo)
        let OceanSpinMirror = Mirror(reflecting: OceanSpinSystemInfo.release)
        let OceanSpinVersion = OceanSpinMirror.children.compactMap { child -> String? in
            guard let value = child.value as? Int8, value != 0 else { return nil }
            return String(UnicodeScalar(UInt8(value)))
        }.joined()
        return OceanSpinVersion.isEmpty ? "23.0.0" : OceanSpinVersion
    }

    private static func OceanSpinSyncCookies(from response: HTTPURLResponse) async {
        let OceanSpinResponseURL = response.url ?? OceanSpinCheckURL
        let OceanSpinHeaderCookies = HTTPCookie.cookies(
            withResponseHeaderFields: response.allHeaderFields as? [String: String] ?? [:],
            for: OceanSpinResponseURL
        )
        let OceanSpinStoredCookies = HTTPCookieStorage.shared.cookies(for: OceanSpinResponseURL) ?? []
        let OceanSpinCookies = Array(Dictionary(grouping: OceanSpinHeaderCookies + OceanSpinStoredCookies, by: \.name).compactMap { $0.value.last })
        let OceanSpinCookieStore = await WKWebsiteDataStore.default().httpCookieStore

        for cookie in OceanSpinCookies {
            await OceanSpinCookieStore.OceanSpinSetCookieAsync(cookie)
        }
    }

    final class OceanSpinRedirectSessionDelegate: NSObject, URLSessionTaskDelegate {
        func urlSession(
            _ OceanSpinSession: URLSession,
            task: URLSessionTask,
            willPerformHTTPRedirection response: HTTPURLResponse,
            newRequest OceanSpinRequest: URLRequest,
            completionHandler: @escaping (URLRequest?) -> Void
        ) {
            var OceanSpinRedirectedRequest = OceanSpinRequest
            OceanSpinRedirectedRequest.setValue(OceanSpinNativeUserAgent, forHTTPHeaderField: "User-Agent")
            OceanSpinRedirectedRequest.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
            OceanSpinRedirectedRequest.setValue(Locale.preferredLanguages.prefix(3).joined(separator: ","), forHTTPHeaderField: "Accept-Language")
            completionHandler(OceanSpinRedirectedRequest)
        }
    }
}

private extension WKHTTPCookieStore {
    func OceanSpinSetCookieAsync(_ cookie: HTTPCookie) async {
        await withCheckedContinuation { continuation in
            setCookie(cookie) {
                continuation.resume()
            }
        }
    }
}
