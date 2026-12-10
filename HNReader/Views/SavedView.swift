import SwiftUI

/// Interstitial view 2: saved stories (stored on device, work offline).
struct SavedView: View {
    @Environment(BookmarksStore.self) private var bookmarks
    @AppStorage(SettingsKeys.showDomain) private var showDomain = true

    var body: some View {
        Group {
            if bookmarks.stories.isEmpty {
                ContentUnavailableView("No Saved Stories",
                                       systemImage: "bookmark",
                                       description: Text("Tap the bookmark on any story to read it later."))
            } else {
                List {
                    ForEach(bookmarks.stories) { story in
                        NavigationLink(value: story) {
                            StoryRow(rank: nil, story: story, showDomain: showDomain)
                        }
                    }
                    .onDelete { offsets in
                        withAnimation { bookmarks.remove(at: offsets) }
                    }
                }
            }
        }
        .navigationTitle("Saved")
    }
}

#Preview("With saved story") {
    NavigationStack { SavedView() }
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.preview)
}

#Preview("Empty") {
    NavigationStack { SavedView() }
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.emptyPreview)
}
