struct NewsApiResponse: Codable {
    let status: String
    let totalResults: Int
    let articles: [NewsApiArticle]
}

struct NewsApiArticle: Codable {
    let source: NewsApiSource?
    let author: String?
    let title: String?
    let description: String?
    let url: String?
    let urlToImage: String?
    let publishedAt: String?
}

struct NewsApiSource: Codable {
    let id: String?
    let name: String?
}
