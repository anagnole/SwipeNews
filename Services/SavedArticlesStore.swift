import Foundation

class SavedArticlesStore: ObservableObject {
    @Published var saved: [Article] = []
    
    private let key = "saved_articles"
    
    init() {
        load()
    }
    
    func saveArticle(_ article: Article) {
        if !saved.contains(where: { $0.id == article.id }) {
            saved.append(article)
            persist()
        }
    }
    
    func deleteArticle(_ article: Article) {
        saved.removeAll { $0.id == article.id }
        persist()
    }
    
    private func persist() {
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let list = try? JSONDecoder().decode([Article].self, from: data)
        else { return }
        
        saved = list
    }
}
