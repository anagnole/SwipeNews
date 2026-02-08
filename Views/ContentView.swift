import SwiftUI

struct ContentView: View {
    
    var body: some View {
        TabView {
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "square.stack.3d.up.fill")
                }

            SavedView()
                   .tabItem {
                       Label("Saved", systemImage: "rectangle.stack.fill")

                   }
            
        }
        
    }
    
}

#Preview {
    ContentView()
        .environmentObject(SavedArticlesStore())
}
