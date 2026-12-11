import SwiftUI

// MARK: - Localized titles

extension StoryFeed {
    var title: LocalizedStringKey {
        switch self {
        case .top: "Top Stories"
        case .new: "New Stories"
        case .best: "Best Stories"
        }
    }

    var systemImage: String {
        switch self {
        case .top: "flame"
        case .new: "sparkles"
        case .best: "star"
        }
    }
}

extension AppAppearance {
    var title: LocalizedStringKey {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

// MARK: - Reusable views

struct HomeButtonLabel: View {
    let title: LocalizedStringKey
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundStyle(Color("Ink"))
            .background(Color.accentColor.opacity(0.2), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// One story in a list: rank, title, domain, score, author, age, comment count.
struct StoryRow: View {
    let rank: Int?
    let story: Story
    let showDomain: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let rank {
                Text(String(rank))
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(Color.accentColor)
                    .frame(minWidth: 24, alignment: .trailing)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(story.title)
                    .font(.headline)
                if showDomain, let domain = story.domain {
                    Text(domain)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                HStack(spacing: 10) {
                    Label(String(story.score), systemImage: "arrow.up")
                    Label(String(story.commentCount), systemImage: "bubble.left")
                    Text(story.author)
                    Text(story.time, format: .relative(presentation: .named))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
}

struct CommentRow: View {
    let comment: Comment

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(comment.author).font(.caption.bold())
                Text(comment.time, format: .relative(presentation: .named))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(comment.text)
                .font(.subheadline)
                .lineLimit(6)
        }
        .padding(.vertical, 2)
    }
}

/// Animated loading state (pulsing newspaper).
struct LoadingView: View {
    @State private var pulse = false

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color.accentColor)
                .scaleEffect(pulse ? 1.15 : 0.9)
                .opacity(pulse ? 1 : 0.6)
                .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: pulse)
                .accessibilityHidden(true)
            ProgressView("Loading stories…")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { pulse = true }
    }
}

#Preview("Rows") {
    List {
        ForEach(Array(Story.samples.enumerated()), id: \.element.id) { index, story in
            StoryRow(rank: index + 1, story: story, showDomain: true)
        }
        ForEach(Comment.samples) { CommentRow(comment: $0) }
    }
}

#Preview("Loading") {
    LoadingView()
}
