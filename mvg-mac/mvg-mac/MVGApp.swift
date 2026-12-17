import SwiftUI

@main
struct MVGApp: App {
    
    @State private var svm = StationViewModel()
    
    private var menuBarTitle: String {
        let line = svm.mvgKitLabelFilter
        guard !line.isEmpty else { return "MVG" }

        let destination = svm.mvgKitDestinationFilter
        return destination.isEmpty ? line : "\(line) " + destination.prefix(2)
    }
    
    var body: some Scene {
        
        Window("macMVG onboarding", id: "onboarding") {
            OnboardingView(model: svm)
                .containerBackground(.thinMaterial, for: .window)
                .toolbarVisibility(.hidden, for: .windowToolbar)
                .background(.thinMaterial)
        }
        .defaultLaunchBehavior(AppSettings.shared.onboardingComplete ? .suppressed : .presented)
        .restorationBehavior(.disabled)
        .windowResizability(.contentSize)
        
        
        Window("Settings", id: "settings") {
            AppSettingsView()
        }
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .windowResizability(.contentSize)
        
        MenuBarExtra {
            StationView(model: svm)
                .frame(width:280)
        } label: {
            Text(menuBarTitle)
        }
        .menuBarExtraStyle(.window)
        
    }
}


#Preview {
    StationView(model: StationViewModel())
        .frame(width:300)
}
