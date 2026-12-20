import Foundation
import Observation

/// Holds headlines and article bodies in memory so navigating back (or switching
/// sections and returning) doesn't spend another API credit.
@MainActor
@Observable
final class NewsViewModel {
    static let sections = ["us", "politics", "world", "sports", "tech", "entertainment"]

    var section = "us"
    private(set) var state: LoadState<[Article]> = .idle

    private let service: DataService
    private var headlineCache: [String: [Article]] = [:]
    private var articleCache: [String: ArticleDetail] = [:]

    init(service: DataService = DataService()) {
        self.service = service
    }

    /// Uses the cache if this section was already loaded.
    func loadIfNeeded() async {
        if let cached = headlineCache[section] {
            state = .loaded(cached)
        } else {
            await load()
        }
    }

    /// Always fetches (pull to refresh, retry, section change after a failure).
    func load() async {
        let requested = section
        state = .loading
        do {
            let articles = try await service.fetchHeadlines(section: requested)
            headlineCache[requested] = articles
            if requested == section { state = .loaded(articles) }
        } catch {
            if requested == section { state = .failed(error.localizedDescription) }
        }
    }

    func article(for url: String) async throws -> ArticleDetail {
        if let cached = articleCache[url] { return cached }
        let detail = try await service.fetchArticle(url: url)
        articleCache[url] = detail
        return detail
    }
}
