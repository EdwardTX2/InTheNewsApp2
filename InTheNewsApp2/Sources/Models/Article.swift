import Foundation

/// Response wrapper for /foxnews/v1/headlines
struct HeadlinesResponse: Decodable {
    let section: String?
    let items: [Article]
    let nextPage: Int?
}

/// One headline in the list.
struct Article: Decodable, Identifiable, Hashable {
    let title: String
    let summary: String?
    let url: String
    let published: Date?
    let type: String?
    let category: String?
    let kicker: String?
    let authors: [Author]?
    let breaking: Bool?
    let image: String?

    var id: String { url }
    var imageURL: URL? { image.flatMap { URL(string: $0) } }
    var authorLine: String? {
        let names = (authors ?? []).map(\.name)
        return names.isEmpty ? nil : names.joined(separator: ", ")
    }
}

/// Authors arrive as {name, url} objects; also accepts a plain string just in case.
struct Author: Decodable, Hashable {
    let name: String
    let url: String?

    private enum CodingKeys: String, CodingKey { case name, url }

    init(from decoder: Decoder) throws {
        if let single = try? decoder.singleValueContainer().decode(String.self) {
            name = single
            url = nil
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        url = try container.decodeIfPresent(String.self, forKey: .url)
    }
}
