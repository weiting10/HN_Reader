import Foundation

/// Anything that can supply stories and comments. Lets tests and previews use fake data.
protocol StoryService {
    func fetchStories(feed: StoryFeed, limit: Int) async throws -> [Story]
    func fetchComments(ids: [Int], limit: Int) async throws -> [Comment]
}

enum StoryServiceError: LocalizedError, Equatable {
    case network(String)
    case invalidResponse
    case badStatus(Int)
    case decoding

    var errorDescription: String? {
        switch self {
        case .network(let message):
            String(localized: "Network problem: \(message)")
        case .invalidResponse:
            String(localized: "The server sent an unexpected response.")
        case .badStatus(let code):
            String(localized: "Server returned status \(code).")
        case .decoding:
            String(localized: "The story data couldn't be read.")
        }
    }
}

/// Live service: official Hacker News API (Firebase). No API key required.
/// Docs: https://github.com/HackerNews/API
struct HackerNewsService: StoryService {
    static let baseURL = URL(string: "https://hacker-news.firebaseio.com/v0/")!

    let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// e.g. https://hacker-news.firebaseio.com/v0/topstories.json → [Int] of story IDs
    static func feedURL(_ feed: StoryFeed) -> URL {
        baseURL.appending(path: "\(feed.endpoint).json")
    }

    /// e.g. https://hacker-news.firebaseio.com/v0/item/8863.json → one item
    static func itemURL(_ id: Int) -> URL {
        baseURL.appending(path: "item/\(id).json")
    }

    func fetchStories(feed: StoryFeed, limit: Int) async throws -> [Story] {
        let ids: [Int] = try await get(Self.feedURL(feed))
        let items = try await fetchItems(Array(ids.prefix(limit)))
        return items.compactMap(Story.init(item:))
    }

    func fetchComments(ids: [Int], limit: Int) async throws -> [Comment] {
        let items = try await fetchItems(Array(ids.prefix(limit)))
        return items.compactMap(Comment.init(item:))
    }

    /// Fetches items in parallel and returns them in the original order.
    private func fetchItems(_ ids: [Int]) async throws -> [HNItem] {
        try await withThrowingTaskGroup(of: (Int, HNItem?).self) { group in
            for (index, id) in ids.enumerated() {
                group.addTask {
                    let item: HNItem? = try await self.get(Self.itemURL(id))
                    return (index, item)
                }
            }
            var results: [(Int, HNItem?)] = []
            for try await result in group {
                results.append(result)
            }
            return results.sorted { $0.0 < $1.0 }.compactMap { $0.1 }
        }
    }

    func get<T: Decodable>(_ url: URL) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw StoryServiceError.network(error.localizedDescription)
        }
        guard let http = response as? HTTPURLResponse else {
            throw StoryServiceError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            throw StoryServiceError.badStatus(http.statusCode)
        }
        return try Self.decode(T.self, from: data)
    }

    static func decode<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            throw StoryServiceError.decoding
        }
    }
}

/// Offline service for previews and UI tests (launch argument `-UITestMockData`).
struct MockStoryService: StoryService {
    var stories: Result<[Story], StoryServiceError> = .success(Story.samples)
    var comments: Result<[Comment], StoryServiceError> = .success(Comment.samples)

    func fetchStories(feed: StoryFeed, limit: Int) async throws -> [Story] {
        Array(try stories.get().prefix(limit))
    }

    func fetchComments(ids: [Int], limit: Int) async throws -> [Comment] {
        guard !ids.isEmpty else { return [] }
        return Array(try comments.get().prefix(limit))
    }
}
