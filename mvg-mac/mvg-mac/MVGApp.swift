import SwiftUI

@main
struct MVGApp: App {
    var body: some Scene {
        MenuBarExtra {
            StationView()
                .frame(width:300)
        } label: {
            Text("MVG")
        }
        .menuBarExtraStyle(.window)
    }
}


#Preview {
    StationView()
        .frame(width:300)
}
