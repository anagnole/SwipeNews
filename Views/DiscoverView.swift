import SwiftUI

struct DiscoverView: View {
    @StateObject var viewModel = DiscoverViewModel()
    @EnvironmentObject var savedStore: SavedArticlesStore

    var body: some View {
        VStack(spacing: 16) {

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.categories, id: \.self) { category in
                        CategoryChip(
                            label: category,
                            isSelected: viewModel.selectedCategory == category
                        ) {
                            viewModel.changeCategory(to: category)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
            }

            Spacer(minLength: 0)

            if viewModel.isLoading && viewModel.filteredQueue.isEmpty {
                ProgressView()
                    .tint(Color("PrimaryColor"))
                    .scaleEffect(1.4)
                    .padding(.top, 60)
            } else {
                if !viewModel.filteredQueue.isEmpty  {

                    ProgressBar(progress: viewModel.progress)
                        .frame(height: 8)
                        .padding(.horizontal, 30)
                        .padding(.bottom, 5)

                    ZStack {
                        ForEach(Array(viewModel.filteredQueue.enumerated()), id: \.element.id) { index, article in
                            let isTop = index == 0

                            SwipeCardView(
                                article: article,
                                onSwipeLeft: { viewModel.swipeLeft(article: article) },
                                onSwipeRight: { viewModel.swipeRight(article: article) }
                            )
                            .scaleEffect(isTop ? 1.0 : 0.96)
                            .offset(y: CGFloat(index) * 8)
                            .zIndex(Double(viewModel.filteredQueue.count - index))
                            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: viewModel.filteredQueue)
                        }
                    }
                    .frame(height: 500)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 10)

                    HStack(spacing: 60) {
                        Button(action: {
                            if let top = viewModel.filteredQueue.first {
                                viewModel.swipeLeft(article: top)
                            }
                        }) {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 10)
                                .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)

                        Button(action: {
                            if let top = viewModel.filteredQueue.first {
                                viewModel.swipeRight(article: top)
                            }
                        }) {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 10)
                                .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 4)

                } else {
                    Text("No articles in this category")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                        .padding(.top, 80)
                }
            }

            Spacer(minLength: 0)
            
        }.onAppear {
            viewModel.inject(store: savedStore)
        }

    }
}
