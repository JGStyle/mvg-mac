//
//  AppSettings.swift
//  mvg-mac
//
//  Created by Josef Schmid on 13.12.26.
//

import Foundation
import Observation
import ServiceManagement

@Observable
class AppSettings {
    
    static let shared = AppSettings()
    
    var favoriteStations: [String: String] {
        didSet {
            UserDefaults.standard.set(
                favoriteStations,
                forKey: "favoriteStations"
            )
        }
    }
    
    var autoStart: Bool {
        get {
            access(keyPath: \.autoStart)
            return SMAppService.mainApp.status == .enabled
        }
        set {
            withMutation(keyPath: \.autoStart) {
                do {
                    if newValue {
                        try SMAppService.mainApp.register()
                    } else {
                        try SMAppService.mainApp.unregister()
                    }
                } catch {
                    print("Login item update failed with \(error)")
                }
            }
        }
    }
    
    var onboardingComplete: Bool {
        didSet {
            UserDefaults.standard.set(
                onboardingComplete,
                forKey: "onboardingComplete"
            )
        }
    }
    
    init() {
        self.favoriteStations = UserDefaults.standard.dictionary(forKey: "favoriteStations") as? [String: String] ?? [:]
        self.onboardingComplete = UserDefaults.standard.bool(forKey: "onboardingComplete")
    }
}
