import SwiftUI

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
}
