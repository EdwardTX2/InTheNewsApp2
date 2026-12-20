import SwiftUI

struct ArticleListView: View {
    @State private var news = NewsViewModel()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("In The News")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Picker("Section", selection: $news.section) {
                            ForEach(NewsViewModel.sections, id: \.self) { section in
                                Text(section.capitalized).tag(section)
                            }
                        }
                    }
                }
                .navigationDestination(for: Article.self) { article in
                    ArticleDetailView(article: article, news: news)
                }
        }
        .task { await news.loadIfNeeded() }
        .onChange(of: news.section) {
            Task { await news.loadIfNeeded() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch news.state {
        case .idle, .loading:
            LoadingView()
        case .failed(let message):
            ErrorView(message: message) {
                Task { await news.load() }
            }
        case .loaded(let articles):
            List(articles) { article in
                NavigationLink(value: article) {
                    ArticleRowView(article: article)
                }
            }
            .listStyle(.plain)
            .refreshable { await news.load() }
        }
    }
}

#Preview {
    ArticleListView()
}
