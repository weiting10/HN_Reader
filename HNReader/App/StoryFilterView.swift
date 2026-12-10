import SwiftUI

// CUSTOM FEATURE — add this file on the `feature/story-filter` branch.
// "Story Filter": pick a feed, type a keyword, set a minimum score, and optionally
// limit to the last 24 hours. The list updates live.
// Acceptance test: every result's title contains the keyword (case-insensitive),
// its score is ≥ the minimum, and (when on) it was posted within 24 hours.
// When nothing matches, the app says so.

enum StoryFilter {
    static func apply(_ stories: [Story],
                      keyword: String,
                      minScore: Int,
                      maxAgeHours: Double?,
                      now: Date = .now) -> [Story] {
        let term = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        return stories.filter { story in
            let matchesKeyword = term.isEmpty || story.title.localizedCaseInsensitiveContains(term)
            let matchesScore = story.score >= minScore
            let matchesAge = maxAgeHours.map { now.timeIntervalSince(story.time) <= $0 * 3600 } ?? true
            return matchesKeyword && matchesScore && matchesAge
        }
    }
}

struct StoryFilterView: View {
    @Environment(StoriesStore.self) private var store
    @AppStorage(SettingsKeys.storyCount) private var storyCount = 20
    @AppStorage(SettingsKeys.showDomain) private var showDomain = true

    @State private var feed: StoryFeed = .top
    @State private var keyword = ""
    @State private var minScore = 0.0
    @State private var last24Hours = false

    private var results: [Story] {
        StoryFilter.apply(store.stories(for: feed),
                          keyword: keyword,
                          minScore: Int(minScore),
                          maxAgeHours: last24Hours ? 24 : nil)
    }

    var body: some View {
        List {
            Section("Filters") {
                Picker("Feed", selection: $feed) {
                    ForEach(StoryFeed.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                TextField("Keyword (e.g. Swift, AI, GPU)", text: $keyword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("keywordField")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Minimum score: \(Int(minScore))")
                    Slider(value: $minScore, in: 0...500, step: 10)
                        .accessibilityIdentifier("scoreSlider")
                }

                Toggle("Posted in the last 24 hours", isOn: $last24Hours)
            }

            Section {
                resultsContent
            } header: {
                Text("\(results.count) matching stories")
                    .contentTransition(.numericText())
            }
        }
        .animation(.default, value: results.map(\.id))
        .navigationTitle("Story Filter")
        .task(id: feed) { await store.loadIfNeeded(feed, limit: storyCount) }
    }

    @ViewBuilder
    private var resultsContent: some View {
        switch store.state(for: feed) {
        case .idle, .loading:
            HStack {
                ProgressView()
                Text("Loading stories…").foregroundStyle(.secondary)
            }
        case .failed(let message):
            VStack(alignment: .leading, spacing: 8) {
                Text(message).foregroundStyle(.secondary)
                Button("Try Again") { Task { await store.load(feed, limit: storyCount) } }
            }
        case .loaded where results.isEmpty:
            Text("No stories match these filters.")
                .foregroundStyle(.secondary)
        case .loaded:
            ForEach(results) { story in
                NavigationLink(value: story) {
                    StoryRow(rank: nil, story: story, showDomain: showDomain)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { StoryFilterView() }
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.preview)
}
