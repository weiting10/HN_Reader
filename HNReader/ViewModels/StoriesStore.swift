import Foundation
import Observation

/// Loads and caches each feed (top / new / best) separately.
@MainActor
@Observable
final class StoriesStore {
    enum LoadState: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private(set) var storiesByFeed: [StoryFeed: [Story]] = [:]
    private(set) var statesByFeed: [StoryFeed: LoadState] = [:]
    private(set) var limitsByFeed: [StoryFeed: Int] = [:]
    let service: any StoryService

    init(service: any StoryService) {
        self.service = service
    }

    func state(for feed: StoryFeed) -> LoadState {
        statesByFeed[feed] ?? .idle
    }

    func stories(for feed: StoryFeed) -> [Story] {
        storiesByFeed[feed] ?? []
    }

    func load(_ feed: StoryFeed, limit: Int) async {
        statesByFeed[feed] = .loading
        do {
            storiesByFeed[feed] = try await service.fetchStories(feed: feed, limit: limit)
            limitsByFeed[feed] = limit
            statesByFeed[feed] = .loaded
        } catch {
            statesByFeed[feed] = .failed(error.localizedDescription)
        }
    }

    /// Loads the first time, or again if the "stories to load" setting changed.
    func loadIfNeeded(_ feed: StoryFeed, limit: Int) async {
        switch state(for: feed) {
        case .idle:
            await load(feed, limit: limit)
        case .loaded where limitsByFeed[feed] != limit:
            await load(feed, limit: limit)
        default:
            break
        }
    }

    func comments(for story: Story, limit: Int = 5) async throws -> [Comment] {
        try await service.fetchComments(ids: story.commentIDs, limit: limit)
    }
}

extension StoriesStore {
    /// Deterministic store for SwiftUI previews (no network).
    static func preview(state: LoadState, feed: StoryFeed = .top) -> StoriesStore {
        let store = StoriesStore(service: MockStoryService())
        store.statesByFeed[feed] = state
        if state == .loaded {
            store.storiesByFeed[feed] = Story.samples
            store.limitsByFeed[feed] = 20
        }
        return store
    }
}
