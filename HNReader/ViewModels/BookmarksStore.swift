import Foundation
import Observation

/// Saved stories, persisted as JSON in UserDefaults so they work offline.
@MainActor
@Observable
final class BookmarksStore {
    private(set) var stories: [Story]
    private let defaults: UserDefaults
    private let key = "savedStories"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        var loaded: [Story] = []
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Story].self, from: data) {
            loaded = decoded
        }
        self.stories = loaded
    }

    func contains(_ story: Story) -> Bool {
        stories.contains { $0.id == story.id }
    }

    func toggle(_ story: Story) {
        if let index = stories.firstIndex(where: { $0.id == story.id }) {
            stories.remove(at: index)
        } else {
            stories.insert(story, at: 0)
        }
        save()
    }

    func remove(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            stories.remove(at: index)
        }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(stories) {
            defaults.set(data, forKey: key)
        }
    }
}

extension BookmarksStore {
    static var preview: BookmarksStore {
        let store = BookmarksStore(defaults: UserDefaults(suiteName: "HNReaderPreview") ?? .standard)
        if let first = Story.samples.first, !store.contains(first) {
            store.toggle(first)
        }
        return store
    }

    static var emptyPreview: BookmarksStore {
        BookmarksStore(defaults: UserDefaults(suiteName: "HNReaderEmptyPreview-\(UUID().uuidString)") ?? .standard)
    }
}
