import Foundation

/// api.sh Fox News endpoints. One method per endpoint. Each call costs 1 credit.
struct DataService {
    var client = APIClient()

    private let baseURL = "https://api.api.sh/foxnews/v1"

    private var headers: [String: String] {
        ["x-api-key": Config.apiKey]
    }

    private func makeURL(_ path: String, query: [String: String]) throws -> URL {
        var components = URLComponents(string: baseURL + path)
        components?.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components?.url else { throw APIError.invalidResponse }
        return url
    }

    func fetchHeadlines(section: String) async throws -> [Article] {
        let url = try makeURL("/headlines", query: ["section": section])
        let response: HeadlinesResponse = try await client.get(url, headers: headers)
        return response.items
    }

    func fetchArticle(url articleURL: String) async throws -> ArticleDetail {
        let url = try makeURL("/article", query: ["url": articleURL])
        return try await client.get(url, headers: headers)
    }
}
