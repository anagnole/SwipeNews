import SwiftUI

struct SavedView: View {
    @EnvironmentObject var savedStore: SavedArticlesStore
    @State private var selectedCategory: String = "All"
    
    func categoryForQuery(_ query: String) -> String {
        switch query {
        case "artificial intelligence": return "AI"
        case "technology": return "Tech"
        case "finance": return "Financial"
        case "science": return "Science"
        case "world": return "World"
        case "video games OR gaming OR playstation OR xbox OR switch OR esports": return "Gaming"
        default: return "All"
        }
    }
    
    private var categories: [String] {
        let unique = Set(savedStore.saved.map { categoryForQuery($0.category) })
        let nonEmpty = unique.filter { count(for: $0) > 0 }
        return Array(nonEmpty).sorted()
    }
    
    private var filteredSaved: [Article] {
        if selectedCategory == "All" { return savedStore.saved }
        return savedStore.saved.filter { categoryForQuery($0.category) == selectedCategory }
    }
    
    private func count(for cat: String) -> Int {
        if cat == "All" { return savedStore.saved.count }
        return savedStore.saved.filter { categoryForQuery($0.category) == cat }.count
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { cat in
                            CategoryChip(
                                label: "\(cat) (\(count(for: cat)))",
                                isSelected: selectedCategory == cat
                            ) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
                
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(filteredSaved) { article in
                            SavedArticleCard(article: article) {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    savedStore.deleteArticle(article)
                                }
                            }
                            .frame(maxWidth: 360)
                            .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                }
            }
        }
    }
}
