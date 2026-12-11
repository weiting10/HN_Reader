import SwiftUI
import UIKit
import UserNotifications

/// Shows notifications as banners even while the app is open.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

@main
struct HNReaderApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var store: StoriesStore
    @State private var bookmarks = BookmarksStore()
    @AppStorage(SettingsKeys.appearance) private var appearanceRaw = AppAppearance.system.rawValue

    init() {
        // UI tests launch with -UITestMockData so they never depend on the network.
        let useMock = ProcessInfo.processInfo.arguments.contains("-UITestMockData")
        let service: any StoryService = useMock ? MockStoryService() : HackerNewsService()
        _store = State(initialValue: StoriesStore(service: service))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(bookmarks)
                .preferredColorScheme(AppAppearance(rawValue: appearanceRaw)?.colorScheme)
        }
    }
}
