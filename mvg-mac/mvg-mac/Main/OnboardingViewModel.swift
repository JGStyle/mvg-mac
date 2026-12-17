//
//  OnboardingViewModel.swift
//  mvg-mac
//

import Foundation
import Observation
import MVGKit
import CoreLocation

@MainActor
@Observable
final class OnboardingViewModel {

    private let settings: AppSettings

    private(set) var nearbyStations: [MVGKit.Station] = []
    private(set) var loadingFailed = false

    init(settings: AppSettings = AppSettings.shared) {
        self.settings = settings
    }

    func loadNearbyStations() async {
        loadingFailed = false
        do {
            guard let location = try await getLocation() else {
                loadingFailed = true
                return
            }
            nearbyStations = try await MVGKit.getNearbyStations(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            )
        } catch {
            loadingFailed = true
        }
    }

    func isFavorite(_ stationGlobalId: String) -> Bool {
        settings.favoriteStations[stationGlobalId] != nil
    }

    func toggleFavorite(_ station: MVGKit.Station) {
        if isFavorite(station.globalId) {
            settings.favoriteStations.removeValue(forKey: station.globalId)
        } else {
            settings.favoriteStations[station.globalId] = station.name
        }
    }
    
    func toggleFavorite(_ stationName: String, stationGlobalId: String) {
        if isFavorite(stationGlobalId) {
            settings.favoriteStations.removeValue(forKey: stationGlobalId)
        } else {
            settings.favoriteStations[stationGlobalId] = stationName
        }
    }
}
