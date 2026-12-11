import SwiftUI

/// UserDefaults keys for the four persisted settings.
enum SettingsKeys {
    static let appearance = "appearance"          // AppAppearance raw value (visible effect, app-wide)
    static let storyCount = "storyCount"          // Int: stories to load per feed
    static let showDomain = "showDomain"          // Bool: show website under titles (visible effect)
    static let digestReminder = "digestReminder"  // Bool: daily notification
}

enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

enum StoryCountOption {
    static let all = [10, 20, 30, 50]
}
