import SwiftUI

class DiscoverViewModel: ObservableObject {
    @Published var queue: [Article] = []
    @Published var selectedCategory: String = "All"
    @Published var swipedCount: Int = 0
    @Published var isLoading = false

    private let newsService = NewsApiService()
    var savedStore: SavedArticlesStore?

    func inject(store: SavedArticlesStore) {
        self.savedStore = store
    }

    // MARK: - NEW: Per-category cache
    @Published var cache: [String: [Article]] = [:]

    @Published private(set) var page: Int = 1
    @Published private(set) var fetchedAllTop = false

    let categories: [String] = [
        "All", "AI", "Tech", "Financial", "Science", "World", "Gaming"
    ]


    func queryForCategory(_ category: String) -> String {
        switch category {
        case "AI": return "artificial intelligence"
        case "Tech": return "technology"
        case "Financial": return "finance"
        case "Science": return "science"
        case "World": return "world"
        case "Gaming": return "video games OR gaming OR playstation OR xbox OR switch OR esports"

        default: return ""
        }
    }

    var filteredQueue: [Article] { queue }

    var progress: Double {
        guard !queue.isEmpty else { return 0 }
        let total = Double(queue.count + swipedCount)
        return Double(swipedCount) / total
    }

    init() {
        loadInitialTop()
    }

    private func resetForCategory() {
        swipedCount = 0
        page = 1
    }

    private func merge(_ articles: [Article], into category: String) {
        var existing = cache[category] ?? []

        for a in articles where !existing.contains(where: { $0.id == a.id }) {
            existing.append(a)
        }

        cache[category] = existing
    }

    // MARK: - LOAD TOP NEWS ("All")
    func loadInitialTop() {
        Task {
            do {
                let items = try await newsService.fetchTopNews()
                DispatchQueue.main.async {
                    self.cache["All"] = items
                    self.queue = items
                    self.fetchedAllTop = true
                }
            } catch { }
        }
    }

    // MARK: - FETCH FOR OTHER CATEGORIES
    private func fetchFor(category: String) {
        guard category != "All" else { return }

        let query = queryForCategory(category)

        Task {
            DispatchQueue.main.async { self.isLoading = true }

            do {
                let items = try await newsService.fetchEverything(query: query, page: page)
                DispatchQueue.main.async {
                    self.merge(items, into: category)
                    self.queue = self.cache[category] ?? []
                    self.page += 1
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async { self.isLoading = false }
            }
        }
    }

    // MARK: - SWITCHING CATEGORY
    func changeCategory(to new: String) {
        selectedCategory = new
        resetForCategory()

        // If we HAVE cached data → use it, don't refetch
        if let cached = cache[new], !cached.isEmpty {
            self.queue = cached
            return
        }

        // Otherwise → fetch fresh
        if new == "All" {
            loadInitialTop()
        } else {
            fetchFor(category: new)
        }
    }

    // MARK: - SWIPE ACTIONS
    func swipeLeft(article: Article) { remove(article) }

    func swipeRight(article: Article) {
        savedStore?.saveArticle(article)
        remove(article)
    }

    private func remove(_ article: Article) {
        swipedCount += 1

        // Remove from cache for current category
        if var arr = cache[selectedCategory] {
            arr.removeAll { $0.id == article.id }
            cache[selectedCategory] = arr
            queue = arr
        }

        // Fetch more only if needed
        if selectedCategory != "All", queue.count < 5 {
            fetchFor(category: selectedCategory)
        }
    }
}
