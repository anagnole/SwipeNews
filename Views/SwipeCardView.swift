import SwiftUI

struct SwipeCardView: View {
    let article: Article
    let onSwipeLeft: () -> Void
    let onSwipeRight: () -> Void

    @State private var offset: CGSize = .zero
    @State private var isExpanded = false
    @State private var lastPosition: CGSize = .zero
    @State private var holdTimer: Timer?
    @State private var isSwiping = false     // determines if drag became a swipe

    private let swipeThreshold: CGFloat = 120
    private let expandDelay: Double = 0.25
    private let swipeDetectionMovement: CGFloat = 10
    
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
        GeometryReader { geo in
            ZStack {
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: article.imageUrl) { phase in
                        if let img = phase.image {
                            img
                                .resizable()
                                .scaledToFill()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                        } else {
                            ZStack {
                                LinearGradient(
                                    colors: [
                                        Color(.cyan),
                                        Color("PrimaryColor")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )

                                Image(systemName: "photo.on.rectangle.angled")
                                    .font(.system(size: 60, weight: .regular))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                        }
                    }

                    LinearGradient(
                        colors: [.black.opacity(0), .black.opacity(0.85)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    .frame(height: isExpanded ? geo.size.height * 0.7 : geo.size.height * 0.4)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(categoryForQuery( article.category).uppercased())
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(.white.opacity(0.9))
                            .clipShape(Capsule())

                        Text(article.title)
                            .font(.title2.bold())
                            .foregroundColor(.white)

                        Text(article.description ?? "")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.85))
                            .lineLimit(isExpanded ? nil : 3)
                    }
                    .padding(20)
                    .background(
                        Group {
                            if isExpanded {
                                BlurView(style: .systemUltraThinMaterialDark)
                                    .opacity(0.75)
                                    .cornerRadius(16)
                                    .transition(.opacity.combined(with: .scale))
                            }
                        }
                    )
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .cornerRadius(20)
                .shadow(radius: 10)
                .offset(offset)
                .rotationEffect(.degrees(Double(offset.width / 20)))
                .scaleEffect(isExpanded ? 1.1 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isExpanded)

                if !isExpanded {
                    HStack {
                        Image(systemName: "xmark")
                            .font(.system(size: 40, weight: .black))
                            .foregroundColor(.white)
                            .shadow(
                                color: .red.opacity(max(0, min(1, Double(-offset.width / 120))) * 0.6),
                                radius: 20 * max(0, min(1, Double(-offset.width / 120)))
                            )
                            .opacity(max(0, min(1, Double(-offset.width / 120))))

                        Spacer()

                        Image(systemName: "heart.fill")
                            .font(.system(size: 40, weight: .black))
                            .foregroundColor(.white)
                            .shadow(
                                color: Color("PrimaryColor").opacity(max(0, min(1, Double(offset.width / 120))) * 0.6),
                                radius: 20 * max(0, min(1, Double(offset.width / 120)))
                            )
                            .opacity(max(0, min(1, Double(offset.width / 120))))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 40)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let movement = abs(value.translation.width) +
                                      abs(value.translation.height)

                        if movement > swipeDetectionMovement {
                            isSwiping = true
                            cancelHold()
                            if isExpanded {
                                withAnimation(.spring()) { isExpanded = false }
                            }
                        } else if !isSwiping {
                            startHoldToExpand()
                        }

                        lastPosition = value.translation

                        if !isExpanded {
                            offset = value.translation
                        }
                    }
                    .onEnded { value in
                        cancelHold()
                        isSwiping = false   // reset

                        if isExpanded {
                            withAnimation(.spring()) { isExpanded = false }
                            offset = .zero
                            return
                        }

                        if value.translation.width > swipeThreshold {
                            swipe(.right)
                        } else if value.translation.width < -swipeThreshold {
                            swipe(.left)
                        } else {
                            offset = .zero
                        }
                    }
            )
        }
    }

    private func startHoldToExpand() {
        guard !isSwiping else { return }    
        guard holdTimer == nil else { return }

        holdTimer = Timer.scheduledTimer(withTimeInterval: expandDelay, repeats: false) { _ in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                isExpanded = true
            }
        }
    }

    private func cancelHold() {
        holdTimer?.invalidate()
        holdTimer = nil
    }

    private enum Direction { case left, right }

    private func swipe(_ direction: Direction) {
        let horizontal: CGFloat = direction == .right ? 1500 : -1500
        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
            offset = CGSize(width: horizontal, height: offset.height)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            if direction == .right { onSwipeRight() }
            else { onSwipeLeft() }
            offset = .zero
        }
    }
}
