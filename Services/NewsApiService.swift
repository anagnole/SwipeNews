import Foundation
import CryptoKit

class NewsApiService {
    private let apiKey = Secrets.newsApiKey
    
    func fetchTopNews() async throws -> [Article] {
        var components = URLComponents(string: "https://newsapi.org/v2/top-headlines")!
        components.queryItems = [
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(
                name: "sources",
                value: "reuters,bbc-news,al-jazeera-english,associated-press,the-guardian-uk,independent"
            ),
            URLQueryItem(name: "pageSize", value: "30"),
            URLQueryItem(name: "apiKey", value: apiKey)
        ]

        let url = components.url!
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(NewsApiResponse.self, from: data)

        var result: [Article] = []

        for api in decoded.articles {
            guard
                let title = api.title,
                let urlStr = api.url,
                let articleURL = URL(string: urlStr),
                let publishedStr = api.publishedAt,
                let publishedDate = ISO8601DateFormatter().date(from: publishedStr)
            else { continue }

            let imageURL = api.urlToImage.flatMap { URL(string: $0) }

            result.append(Article(
                title: title,
                description: api.description,
                url: articleURL,
                imageUrl: imageURL,
                publishedAt: publishedDate,
                category: "All"
            ))
        }

        return result
    }

    
    func fetchEverything(query: String, page: Int) async throws -> [Article] {
        var components = URLComponents(string: "https://newsapi.org/v2/everything")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "sortBy", value: "publishedAt"),
            URLQueryItem(name: "pageSize", value: "20"),
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "apiKey", value: apiKey)
        ]
        
        let url = components.url!
        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(NewsApiResponse.self, from: data)
        
        var result: [Article] = []
        
        for api in decoded.articles {
            guard
                let title = api.title,
                let urlStr = api.url,
                let articleURL = URL(string: urlStr),
                let publishedAtString = api.publishedAt,
                let publishedDate = ISO8601DateFormatter().date(from: publishedAtString)
            else { continue }
            
            let imageURL = api.urlToImage.flatMap { URL(string: $0) }
            
            let article = Article(
                title: title,
                description: api.description,
                url: articleURL,
                imageUrl: imageURL,
                publishedAt: publishedDate,
                category: query
            )
            
            result.append(article)
        }
        
        return result
    }
}
