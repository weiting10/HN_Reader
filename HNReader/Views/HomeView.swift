import SwiftUI

/// Interstitial view 1: home hub.
struct HomeView: View {
    @State private var spin = 0.0

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "newspaper.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(Color.accentColor)
                    .rotation3DEffect(.degrees(spin), axis: (x: 0, y: 1, z: 0))
                    .onTapGesture {
                        withAnimation(.spring(duration: 0.8, bounce: 0.4)) { spin += 360 }
                    }
                    .accessibilityHidden(true)
                    .padding(.top, 24)

                VStack(spacing: 6) {
                    Text("HN Reader")
                        .font(.largeTitle.bold())
                    Text("Today's top tech stories from Hacker News")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 12) {
                    ForEach(StoryFeed.allCases) { feed in
                        NavigationLink(value: Route.feed(feed)) {
                            HomeButtonLabel(title: feed.title, systemImage: feed.systemImage)
                        }
                        .accessibilityIdentifier("feed-\(feed.rawValue)")
                    }

                    // CUSTOM FEATURE (add on the feature branch):
                    // NavigationLink(value: Route.filter) {
                    //     HomeButtonLabel(title: "Story Filter", systemImage: "line.3.horizontal.decrease.circle")
                    // }
                    // .accessibilityIdentifier("filterButton")

                    NavigationLink(value: Route.saved) {
                        HomeButtonLabel(title: "Saved", systemImage: "bookmark")
                    }
                    .accessibilityIdentifier("savedButton")

                    NavigationLink(value: Route.settings) {
                        HomeButtonLabel(title: "Settings", systemImage: "gearshape")
                    }
                    .accessibilityIdentifier("settingsButton")

                    NavigationLink(value: Route.about) {
                        HomeButtonLabel(title: "About", systemImage: "info.circle")
                    }
                    .accessibilityIdentifier("infoButton")
                }
            }
            .padding()
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .navigationDestination(for: Route.self) { _ in Text("Preview destination") }
    }
    .environment(StoriesStore.preview(state: .loaded))
    .environment(BookmarksStore.preview)
}
