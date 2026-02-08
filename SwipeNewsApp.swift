import SwiftUI

@main
struct SwipeNewsApp: App {
    @StateObject var savedStore = SavedArticlesStore()

    let persistence = PersistenceController.shared
    

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        // Slight tint — very subtle
        appearance.backgroundColor = UIColor.white.withAlphaComponent(0.8)

        // Remove harsh default shadow line
        appearance.shadowColor = UIColor.black.withAlphaComponent(0.25)

        // Selected tab styling
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(named: "PrimaryColor")
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(named: "PrimaryColor")!
        ]
        
        // Unselected styling
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.systemGray3
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.systemGray3
        ]
        
        
        
        // Apply globally
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }



    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .accentColor(Color("PrimaryColor"))
                .environmentObject(savedStore)

        }
    }
}
