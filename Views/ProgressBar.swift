import SwiftUI

struct ProgressBar: View {
    let progress: Double  

    var body: some View {
        ZStack(alignment: .leading) {

            // Background track (glass)
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
                .opacity(0.8)

            // Filled portion
            RoundedRectangle(cornerRadius: 8)
                .fill(Color("PrimaryColor").opacity(0.8))
                .frame(width: UIScreen.main.bounds.width * CGFloat(progress) - 80)
                .animation(.easeInOut(duration: 0.25), value: progress)
        }
    }
}
