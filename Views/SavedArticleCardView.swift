import SwiftUI

struct SavedArticleCard: View {
    let article: Article
    let onDelete: () -> Void

    private let photoWidth: CGFloat = 320
    private let photoHeight: CGFloat = 190
    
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

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(categoryForQuery(article.category).uppercased())
                .font(.caption)
                .fontWeight(.bold)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.blue.opacity(0.15))
                .foregroundColor(.blue)
                .cornerRadius(12)

            if let url = article.imageUrl {
                AsyncImage(url: url) { phase in
                    if let img = phase.image {
                        img
                            .resizable()
                            .scaledToFill()
                            .frame(width: photoWidth, height: photoHeight)
                            .clipped()
                            .cornerRadius(14)
                    } else {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: photoWidth, height: photoHeight)
                    }
                }
            }

            Text(article.title)
                .font(.headline)
                .foregroundColor(.primary)

            if let desc = article.description {
                Text(desc)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(4)
            }

            Divider()
                .padding(.vertical, 4)

            HStack {
                Label("Source", systemImage: "globe")
                    .foregroundColor(.blue)
                    .font(.subheadline)

                Spacer()

                Button("Read full article") {
                    if let url = URL(string: article.url.absoluteString) {
                        UIApplication.shared.open(url)
                    }
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }

            Button(role: .destructive) {
                onDelete()
            } label: {
                HStack {
                    Image(systemName: "trash")
                    Text("Remove")
                }
                .frame(maxWidth: .infinity)
                .padding(8)
            }
            .padding(.top, 6)
        }
        .padding(16)
        .frame(maxWidth: photoWidth + 32)
        .frame(maxWidth: .infinity, alignment: .center)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
        )
        .transition(.asymmetric(
            insertion: .opacity.animation(.easeOut(duration: 0.15)),
            removal: AnyTransition.move(edge: .trailing)
                .combined(with: .opacity)
                .animation(.easeInOut(duration: 0.25))
        ))
    }
}
