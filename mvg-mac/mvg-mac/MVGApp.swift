import SwiftUI

@main
struct MVGApp: App {
    var body: some Scene {
        MenuBarExtra("MVG", systemImage: "tram.fill") {
            ContentView()
                .frame(width:300)
        }
        .menuBarExtraStyle(.window)
    }
}
