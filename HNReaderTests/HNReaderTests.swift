import XCTest
@testable import HNReader

/// Returns canned HTTP responses (by URL path) so networking is tested without the internet.
final class StubURLProtocol: URLProtocol {
    nonisolated(unsafe) static var responses: [String: (status: Int, body: Data)] = [:]

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let path = request.url?.path() ?? ""
        let stub = Self.responses[path] ?? (404, Data())
        let response = HTTPURLResponse(url: request.url!, statusCode: stub.status,
                                       httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: stub.body)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class HNReaderTests: XCTestCase {

    private let storyJSON = Data("""
    {"by":"dhouston","descendants":71,"id":8863,"kids":[8952,9224],"score":111,
     "time":1175714200,"title":"My YC app: Dropbox - Throw away your USB drive",
     "type":"story","url":"http://www.getdropbox.com/u/2/screencast.html"}
    """.utf8)

    private let commentJSON = Data("""
    {"by":"norvig","id":2921983,"parent":2921506,
     "text":"Aw shucks, guys &#x27;n&#x27; gals.<p>Second paragraph &amp; more.",
     "time":1314211127,"type":"comment"}
    """.utf8)

    override func tearDown() {
        StubURLProtocol.responses = [:]
        super.tearDown()
    }

    @MainActor
    private func stubbedService() -> HackerNewsService {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        return HackerNewsService(session: URLSession(configuration: config))
    }

    // MARK: Request construction

    @MainActor
    func testFeedAndItemURLs() {
        XCTAssertEqual(HackerNewsService.feedURL(.top).absoluteString,
                       "https://hacker-news.firebaseio.com/v0/topstories.json")
        XCTAssertEqual(HackerNewsService.feedURL(.best).absoluteString,
                       "https://hacker-news.firebaseio.com/v0/beststories.json")
        XCTAssertEqual(HackerNewsService.itemURL(8863).absoluteString,
                       "https://hacker-news.firebaseio.com/v0/item/8863.json")
    }

    // MARK: Decoding and mapping

    @MainActor
    func testStoryMapsAllDataPoints() throws {
        let item = try HackerNewsService.decode(HNItem.self, from: storyJSON)
        let story = try XCTUnwrap(Story(item: item))
        XCTAssertEqual(story.id, 8863)
        XCTAssertEqual(story.title, "My YC app: Dropbox - Throw away your USB drive")
        XCTAssertEqual(story.author, "dhouston")
        XCTAssertEqual(story.score, 111)
        XCTAssertEqual(story.commentCount, 71)
        XCTAssertEqual(story.time, Date(timeIntervalSince1970: 1_175_714_200))
        XCTAssertEqual(story.url?.absoluteString, "http://www.getdropbox.com/u/2/screencast.html")
        XCTAssertEqual(story.domain, "getdropbox.com")
        XCTAssertEqual(story.commentIDs, [8952, 9224])
        XCTAssertEqual(story.discussionURL.absoluteString, "https://news.ycombinator.com/item?id=8863")
    }

    @MainActor
    func testCommentHTMLIsCleaned() throws {
        let item = try HackerNewsService.decode(HNItem.self, from: commentJSON)
        let comment = try XCTUnwrap(Comment(item: item))
        XCTAssertEqual(comment.author, "norvig")
        XCTAssertEqual(comment.text, "Aw shucks, guys 'n' gals.\n\nSecond paragraph & more.")
    }

    @MainActor
    func testDeletedOrUntitledItemsAreSkipped() throws {
        let deleted = try HackerNewsService.decode(HNItem.self, from: Data(#"{"id":1,"deleted":true,"time":1}"#.utf8))
        XCTAssertNil(Story(item: deleted))
        let noTitle = try HackerNewsService.decode(HNItem.self, from: Data(#"{"id":2,"time":1,"by":"x"}"#.utf8))
        XCTAssertNil(Story(item: noTitle))
    }

    @MainActor
    func testNullItemDecodesAsNil() throws {
        let item = try HackerNewsService.decode(HNItem?.self, from: Data("null".utf8))
        XCTAssertNil(item)
    }

    @MainActor
    func testMalformedJSONThrowsDecodingError() {
        XCTAssertThrowsError(try HackerNewsService.decode([Int].self, from: Data("not json".utf8))) { error in
            XCTAssertEqual(error as? StoryServiceError, .decoding)
        }
    }

    // MARK: Networking (stubbed)

    @MainActor
    func testFetchStoriesEndToEndKeepsOrderAndSkipsNull() async throws {
        StubURLProtocol.responses = [
            "/v0/topstories.json": (200, Data("[8863, 1, 999]".utf8)),
            "/v0/item/8863.json": (200, storyJSON),
            "/v0/item/1.json": (200, Data("null".utf8)),
            "/v0/item/999.json": (200, Data(#"{"id":999,"title":"Second","by":"a","time":1,"score":5}"#.utf8))
        ]
        let stories = try await stubbedService().fetchStories(feed: .top, limit: 3)
        XCTAssertEqual(stories.map(\.id), [8863, 999])
    }

    @MainActor
    func testLimitIsRespected() async throws {
        StubURLProtocol.responses = [
            "/v0/newstories.json": (200, Data("[8863, 999]".utf8)),
            "/v0/item/8863.json": (200, storyJSON),
            "/v0/item/999.json": (200, Data(#"{"id":999,"title":"Second","by":"a","time":1}"#.utf8))
        ]
        let stories = try await stubbedService().fetchStories(feed: .new, limit: 1)
        XCTAssertEqual(stories.map(\.id), [8863])
    }

    @MainActor
    func testServerErrorThrowsBadStatus() async {
        StubURLProtocol.responses = ["/v0/topstories.json": (503, Data())]
        do {
            _ = try await stubbedService().fetchStories(feed: .top, limit: 5)
            XCTFail("Expected an error")
        } catch {
            XCTAssertEqual(error as? StoryServiceError, .badStatus(503))
        }
    }

    // MARK: Store

    @MainActor
    func testStoreLoadSuccess() async {
        let store = StoriesStore(service: MockStoryService())
        await store.load(.top, limit: 20)
        XCTAssertEqual(store.state(for: .top), .loaded)
        XCTAssertEqual(store.stories(for: .top).count, Story.samples.count)
        XCTAssertEqual(store.state(for: .new), .idle, "Feeds are cached separately")
    }

    @MainActor
    func testStoreLoadFailureSetsErrorState() async {
        let store = StoriesStore(service: MockStoryService(stories: .failure(.badStatus(500))))
        await store.load(.top, limit: 20)
        guard case .failed = store.state(for: .top) else {
            return XCTFail("Expected failed state")
        }
        XCTAssertTrue(store.stories(for: .top).isEmpty)
    }

    @MainActor
    func testStoreReloadsWhenLimitChanges() async {
        let store = StoriesStore(service: MockStoryService())
        await store.loadIfNeeded(.top, limit: 1)
        XCTAssertEqual(store.stories(for: .top).count, 1)
        await store.loadIfNeeded(.top, limit: 3)
        XCTAssertEqual(store.stories(for: .top).count, 3)
    }

    // MARK: Bookmarks

    @MainActor
    func testBookmarksPersist() throws {
        let suite = "HNReaderTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        let story = Story.samples[0]

        BookmarksStore(defaults: defaults).toggle(story)
        let reloaded = BookmarksStore(defaults: defaults)
        XCTAssertTrue(reloaded.contains(story))
        XCTAssertEqual(reloaded.stories.first?.title, story.title)

        defaults.removePersistentDomain(forName: suite)
    }
}
