//
//  AppSettings.swift
//  mvg-mac
//
//  Created by Josef Schmid on 13.12.26.
//

import Foundation
import Observation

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
        didSet {
            UserDefaults.standard.set(
                autoStart,
                forKey: "autostart"
            )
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
        self.autoStart = UserDefaults.standard.bool(forKey: "autostart")
        self.onboardingComplete = UserDefaults.standard.bool(forKey: "onboardingComplete")
    }
}
