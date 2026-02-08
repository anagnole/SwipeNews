import Foundation

struct Article: Identifiable, Equatable, Encodable, Decodable {
    let id: String
    let title: String
    let description: String?
    let url: URL
    let imageUrl: URL?
    let publishedAt: Date
    var category: String
    
    init(
        title: String,
        description: String?,
        url: URL,
        imageUrl: URL?,
        publishedAt: Date,
        category: String
    ) {
        self.id = url.absoluteString
        self.title = title
        self.description = description
        self.url = url
        self.imageUrl = imageUrl
        self.publishedAt = publishedAt
        self.category = category
    }
    
    static func == (lhs: Article, rhs: Article) -> Bool {
        lhs.id == rhs.id
    }
}
