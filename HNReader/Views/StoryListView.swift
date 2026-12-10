import SwiftUI

/// API view 1: ranked list of stories (title, domain, score, comments, author, age).
struct StoryListView: View {
    let feed: StoryFeed
    @Environment(StoriesStore.self) private var store
    @AppStorage(SettingsKeys.storyCount) private var storyCount = 20
    @AppStorage(SettingsKeys.showDomain) private var showDomain = true

    var body: some View {
        content
            .navigationTitle(feed.title)
            .task { await store.loadIfNeeded(feed, limit: storyCount) }
    }

    @ViewBuilder
    private var content: some View {
        switch store.state(for: feed) {
        case .idle, .loading:
            LoadingView()
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't Load Stories", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try Again") {
                    Task { await store.load(feed, limit: storyCount) }
                }
                .buttonStyle(.borderedProminent)
            }
        case .loaded where store.stories(for: feed).isEmpty:
            ContentUnavailableView {
                Label("No Stories", systemImage: "newspaper")
            } description: {
                Text("This feed is empty right now.")
            } actions: {
                Button("Try Again") {
                    Task { await store.load(feed, limit: storyCount) }
                }
            }
        case .loaded:
            List {
                ForEach(Array(store.stories(for: feed).enumerated()), id: \.element.id) { index, story in
                    NavigationLink(value: story) {
                        StoryRow(rank: index + 1, story: story, showDomain: showDomain)
                    }
                }
            }
            .animation(.default, value: showDomain)
            .refreshable { await store.load(feed, limit: storyCount) }
            .accessibilityIdentifier("storyList")
        }
    }
}

#Preview("Loaded") {
    NavigationStack { StoryListView(feed: .top) }
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.preview)
}

#Preview("Loading") {
    NavigationStack { StoryListView(feed: .top) }
        .environment(StoriesStore.preview(state: .loading))
        .environment(BookmarksStore.preview)
}

#Preview("Empty") {
    let store = StoriesStore(service: MockStoryService(stories: .success([])))
    return NavigationStack { StoryListView(feed: .new) }
        .environment(store)
        .environment(BookmarksStore.preview)
}

#Preview("Error") {
    NavigationStack { StoryListView(feed: .top) }
        .environment(StoriesStore.preview(state: .failed("The Internet connection appears to be offline.")))
        .environment(BookmarksStore.preview)
}
