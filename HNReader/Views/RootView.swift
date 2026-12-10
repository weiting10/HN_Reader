import SwiftUI

/// Every screen the app can push. All navigation uses values, so
/// SwiftUI keeps one consistent stack (mixing styles causes pages to
/// appear underneath the current one).
enum Route: Hashable {
    case feed(StoryFeed)
    case saved
    case settings
    case about
    // CUSTOM FEATURE (feature branch): add `case filter`
}

struct RootView: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            HomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .feed(let feed): StoryListView(feed: feed)
                    case .saved: SavedView()
                    case .settings: SettingsView()
                    case .about: InfoView()
                    // CUSTOM FEATURE (feature branch): case .filter: StoryFilterView()
                    }
                }
                .navigationDestination(for: Story.self) { story in
                    StoryDetailView(story: story)
                }
        }
    }
}

#Preview {
    RootView()
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.preview)
}
