import SwiftUI
import SwiftData

@main
struct projetUA3App: App {
    @State private var locationManager = LocationManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(locationManager)
                .onAppear {
                    locationManager.demanderAutorisation()
                }
        }
        .modelContainer(for: Lieu.self)
    }
}
