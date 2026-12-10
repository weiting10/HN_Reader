import XCTest
@testable import HNReader

// Add to the HNReaderTests target on the feature branch.
// These are the custom feature's acceptance tests.
final class StoryFilterTests: XCTestCase {

    @MainActor
    private func makeStory(id: Int, title: String, score: Int, hoursAgo: Double, now: Date) -> Story {
        Story(id: id, title: title, author: "tester", score: score, commentCount: 0,
              time: now.addingTimeInterval(-hoursAgo * 3600), url: nil, text: nil,
              commentIDs: [], kind: "story")
    }

    @MainActor
    func testKeywordIsCaseInsensitive() {
        let now = Date()
        let stories = [makeStory(id: 1, title: "Learning SwiftUI fast", score: 50, hoursAgo: 1, now: now),
                       makeStory(id: 2, title: "Rust in the kernel", score: 50, hoursAgo: 1, now: now)]
        let result = StoryFilter.apply(stories, keyword: "swiftui", minScore: 0, maxAgeHours: nil, now: now)
        XCTAssertEqual(result.map(\.id), [1])
    }

    @MainActor
    func testEveryResultMeetsAllFilters() {
        let now = Date()
        let stories = [makeStory(id: 1, title: "GPU news", score: 300, hoursAgo: 2, now: now),
                       makeStory(id: 2, title: "GPU news", score: 20, hoursAgo: 2, now: now),
                       makeStory(id: 3, title: "GPU news", score: 400, hoursAgo: 48, now: now),
                       makeStory(id: 4, title: "CPU news", score: 400, hoursAgo: 1, now: now)]
        let result = StoryFilter.apply(stories, keyword: "GPU", minScore: 100, maxAgeHours: 24, now: now)
        XCTAssertEqual(result.map(\.id), [1])
        for story in result {
            XCTAssertTrue(story.title.localizedCaseInsensitiveContains("gpu"))
            XCTAssertGreaterThanOrEqual(story.score, 100)
            XCTAssertLessThanOrEqual(now.timeIntervalSince(story.time), 24 * 3600)
        }
    }

    @MainActor
    func testEmptyKeywordKeepsEverythingAboveScore() {
        let now = Date()
        let stories = [makeStory(id: 1, title: "A", score: 10, hoursAgo: 1, now: now),
                       makeStory(id: 2, title: "B", score: 5, hoursAgo: 1, now: now)]
        XCTAssertEqual(StoryFilter.apply(stories, keyword: "  ", minScore: 10, maxAgeHours: nil, now: now).map(\.id), [1])
    }

    @MainActor
    func testNoMatchReturnsEmpty() {
        XCTAssertTrue(StoryFilter.apply(Story.samples, keyword: "zzz-no-match", minScore: 0, maxAgeHours: nil).isEmpty)
        XCTAssertTrue(StoryFilter.apply([], keyword: "", minScore: 0, maxAgeHours: nil).isEmpty)
    }
}
