import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            CarteView()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Carte")
                }

            ListeLieuxView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Mes lieux")
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(LocationManager())
        .modelContainer(for: Lieu.self, inMemory: true)
}
