import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("Prayers", systemImage: "book.fill") {
                HomeView()
            }

            Tab("About", systemImage: "info.circle") {
                AboutView()
            }
        }
    }
}
