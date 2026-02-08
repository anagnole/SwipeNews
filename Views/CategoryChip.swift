import SwiftUI

struct CategoryChip: View {
    let label: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Text(label)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                ZStack {
                    if isSelected {
                        // Tinted frosted glass
                        Capsule()
                            .fill(Color("PrimaryColor").opacity(0.55))
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                            .overlay(
                                // DARKER stroke for depth
                                Capsule()
                                    .stroke(
                                        Color("PrimaryColor").opacity(0.9),
                                        lineWidth: 1.2
                                    )
                            )
                            .shadow(
                                color: Color("PrimaryColor").opacity(0.28),
                                radius: 6,
                                y: 3
                            )
                    } else {
                        // Default glass chip
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .overlay(
                                Capsule()
                                    .stroke(Color.black.opacity(0.08), lineWidth: 0.7)
                            )
                    }
                }
            )
            .foregroundColor(isSelected ? .white : .primary.opacity(0.8))
            .clipShape(Capsule())
            .onTapGesture { onTap() }
            .animation(.spring(response: 0.28, dampingFraction: 0.85), value: isSelected)
    }
}
