import SwiftUI

/// API view 2: full story details plus the top comments (fetched from the API).
struct StoryDetailView: View {
    let story: Story
    @Environment(StoriesStore.self) private var store
    @Environment(BookmarksStore.self) private var bookmarks

    private enum CommentState: Equatable {
        case loading
        case loaded([Comment])
        case failed(String)
    }

    @State private var commentState: CommentState = .loading
    @State private var showScore = false

    private var isSaved: Bool { bookmarks.contains(story) }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(story.title)
                        .font(.title3.bold())
                    if let domain = story.domain {
                        Text(domain)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Text("\(showScore ? story.score : 0) points")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(Color.accentColor)
                        .contentTransition(.numericText())
                }
                .padding(.vertical, 4)
            }

            Section("Details") {
                LabeledContent("Author") { Text(story.author) }
                LabeledContent("Posted") {
                    Text(story.time, format: .dateTime.month().day().hour().minute())
                }
                LabeledContent("Comments") { Text(String(story.commentCount)) }
                LabeledContent("Type") { Text(story.kind.capitalized) }
            }

            if let text = story.text {
                Section("Post") {
                    Text(text)
                }
            }

            Section {
                if let url = story.url {
                    Link(destination: url) {
                        Label("Open Article", systemImage: "safari")
                    }
                }
                Link(destination: story.discussionURL) {
                    Label("View Discussion on Hacker News", systemImage: "bubble.left.and.bubble.right")
                }
            }

            Section {
                commentsContent
            } header: {
                Text("Top Comments")
            } footer: {
                Text("Data from the Hacker News API")
            }
        }
        .navigationTitle("Story")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    bookmarks.toggle(story)
                } label: {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(Color.accentColor)
                        .symbolEffect(.bounce, value: isSaved)
                }
                .accessibilityLabel(isSaved ? Text("Remove from Saved") : Text("Save Story"))
                .accessibilityIdentifier("bookmarkToggle")
            }
        }
        .task {
            withAnimation(.easeOut(duration: 0.8)) { showScore = true }
            await loadComments()
        }
    }

    @ViewBuilder
    private var commentsContent: some View {
        switch commentState {
        case .loading:
            HStack {
                ProgressView()
                Text("Loading comments…").foregroundStyle(.secondary)
            }
        case .failed(let message):
            VStack(alignment: .leading, spacing: 8) {
                Text(message).foregroundStyle(.secondary)
                Button("Try Again") { Task { await loadComments() } }
            }
        case .loaded(let comments) where comments.isEmpty:
            Text("No comments yet.").foregroundStyle(.secondary)
        case .loaded(let comments):
            ForEach(comments) { CommentRow(comment: $0) }
        }
    }

    private func loadComments() async {
        commentState = .loading
        do {
            commentState = .loaded(try await store.comments(for: story))
        } catch {
            commentState = .failed(error.localizedDescription)
        }
    }
}

#Preview("Link story") {
    NavigationStack { StoryDetailView(story: Story.samples[0]) }
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.preview)
}

#Preview("Ask HN, no comments") {
    NavigationStack { StoryDetailView(story: Story.samples[2]) }
        .environment(StoriesStore.preview(state: .loaded))
        .environment(BookmarksStore.preview)
}

#Preview("Comments error") {
    NavigationStack { StoryDetailView(story: Story.samples[0]) }
        .environment(StoriesStore(service: MockStoryService(comments: .failure(.badStatus(503)))))
        .environment(BookmarksStore.preview)
}
