import Foundation

/// Response from /foxnews/v1/article. Extra fields (raw, cached, credits_used...) are ignored.
struct ArticleDetail: Decodable {
    let url: String
    let headline: String
    let description: String?
    let authors: [Author]?
    let published: Date?
    let updated: Date?
    let section: String?
    let category: String?
    let tags: [String]?
    let opinion: Bool?
    let image: String?
    let body: [BodyBlock]?
    let images: [ArticleImage]?

    var imageURL: URL? { image.flatMap { URL(string: $0) } }
    var authorLine: String? {
        let names = (authors ?? []).map(\.name)
        return names.isEmpty ? nil : names.joined(separator: ", ")
    }
}

struct BodyBlock: Decodable {
    let type: String   // "paragraph" or "heading"
    let text: String
}

struct ArticleImage: Decodable {
    let url: String
    let caption: String?
    let alt: String?
}
