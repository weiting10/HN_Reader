import Foundation

// MARK: - Raw API item

/// Any Hacker News item (story, comment, job, poll) from `/v0/item/<id>.json`.
/// Every field is optional in the API, so every field is optional here.
struct HNItem: Decodable {
    let id: Int
    let type: String?
    let by: String?
    let time: TimeInterval?
    let title: String?
    let url: String?
    let text: String?
    let score: Int?
    let descendants: Int?
    let kids: [Int]?
    let deleted: Bool?
    let dead: Bool?
}

// MARK: - Feeds

enum StoryFeed: String, CaseIterable, Identifiable, Codable {
    case top, new, best
    var id: String { rawValue }

    /// Path component of the feed endpoint, e.g. `topstories` → `/v0/topstories.json`.
    var endpoint: String { "\(rawValue)stories" }
}

// MARK: - App models

/// A story shown in the app. Data points mapped from the API:
/// title, score, author, comment count, time, URL/domain, type, and post text.
struct Story: Identifiable, Hashable, Codable {
    let id: Int
    let title: String
    let author: String
    let score: Int
    let commentCount: Int
    let time: Date
    let url: URL?
    let text: String?
    let commentIDs: [Int]
    let kind: String

    /// Website the story links to, without "www.".
    var domain: String? {
        guard let host = url?.host() else { return nil }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    /// The story's discussion page on news.ycombinator.com.
    var discussionURL: URL {
        URL(string: "https://news.ycombinator.com/item?id=\(id)")!
    }
}

struct Comment: Identifiable, Hashable {
    let id: Int
    let author: String
    let text: String
    let time: Date
}

// MARK: - Mapping

extension Story {
    /// Returns nil for deleted/dead items or items without a title or time.
    init?(item: HNItem) {
        guard item.deleted != true, item.dead != true,
              let title = item.title, !title.isEmpty,
              let time = item.time
        else { return nil }

        self.id = item.id
        self.title = title
        self.author = item.by ?? "unknown"
        self.score = item.score ?? 0
        self.commentCount = item.descendants ?? 0
        self.time = Date(timeIntervalSince1970: time)
        self.url = item.url.flatMap { URL(string: $0) }
        self.text = item.text.map(HTMLText.plain)
        self.commentIDs = item.kids ?? []
        self.kind = item.type ?? "story"
    }
}

extension Comment {
    init?(item: HNItem) {
        guard item.deleted != true, item.dead != true,
              let text = item.text, let author = item.by, let time = item.time
        else { return nil }
        self.id = item.id
        self.author = author
        self.text = HTMLText.plain(text)
        self.time = Date(timeIntervalSince1970: time)
    }
}

/// Hacker News sends comment and post text as small HTML snippets.
enum HTMLText {
    private static let entities: [(String, String)] = [
        ("&quot;", "\""), ("&#x27;", "'"), ("&#39;", "'"), ("&#x2F;", "/"),
        ("&gt;", ">"), ("&lt;", "<"), ("&amp;", "&")   // &amp; last
    ]

    static func plain(_ html: String) -> String {
        var result = html.replacingOccurrences(of: "<p>", with: "\n\n")
        result = result.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        for (entity, character) in entities {
            result = result.replacingOccurrences(of: entity, with: character)
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Sample data (previews, UI tests)

extension Story {
    static let samples: [Story] = [
        Story(id: 9_000_001, title: "Show HN: I built a tiny SwiftUI reader for Hacker News",
              author: "sample_dev", score: 312, commentCount: 87,
              time: Date.now.addingTimeInterval(-2 * 3600),
              url: URL(string: "https://www.example.com/swiftui-reader"), text: nil,
              commentIDs: [9_100_001, 9_100_002], kind: "story"),
        Story(id: 9_000_002, title: "How GPU power draw can leak what a model is doing",
              author: "volt_watcher", score: 145, commentCount: 23,
              time: Date.now.addingTimeInterval(-9 * 3600),
              url: URL(string: "https://research.example.org/gpu-side-channels"), text: nil,
              commentIDs: [9_100_003], kind: "story"),
        Story(id: 9_000_003, title: "Ask HN: What are you building this winter?",
              author: "curious_cat", score: 58, commentCount: 0,
              time: Date.now.addingTimeInterval(-30 * 3600),
              url: nil, text: "Side projects, hardware, anything. Share what you're working on!",
              commentIDs: [], kind: "story")
    ]
}

extension Comment {
    static let samples: [Comment] = [
        Comment(id: 9_100_001, author: "reader_one",
                text: "Nice work! The loading animation is a great touch.",
                time: Date.now.addingTimeInterval(-3600)),
        Comment(id: 9_100_002, author: "swift_fan",
                text: "Did you use the official Firebase API? Curious how you handled rate limits.",
                time: Date.now.addingTimeInterval(-1800))
    ]
}
