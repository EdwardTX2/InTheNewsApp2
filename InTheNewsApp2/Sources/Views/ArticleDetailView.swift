import SwiftUI

struct ArticleDetailView: View {
    let article: Article
    let news: NewsViewModel

    @State private var state: LoadState<ArticleDetail> = .idle

    var body: some View {
        Group {
            switch state {
            case .idle, .loading:
                LoadingView()
            case .failed(let message):
                ErrorView(message: message) {
                    Task { await load() }
                }
            case .loaded(let detail):
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        if let imageURL = detail.imageURL {
                            AsyncImage(url: imageURL) { image in
                                image.resizable().scaledToFit()
                            } placeholder: {
                                Rectangle().fill(.quaternary).aspectRatio(16/9, contentMode: .fit)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Text(detail.headline)
                            .font(.title2.bold())

                        if let author = detail.authorLine {
                            Text("By \(author)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        if let published = detail.published {
                            Text(published.formatted(date: .long, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        ForEach(Array((detail.body ?? []).enumerated()), id: \.offset) { _, block in
                            if block.type == "heading" {
                                Text(block.text).font(.headline)
                            } else {
                                Text(block.text)
                            }
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task { if case .idle = state { await load() } }
    }

    private func load() async {
        state = .loading
        do {
            state = .loaded(try await news.article(for: article.url))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
