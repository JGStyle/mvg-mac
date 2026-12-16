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

    /// Looks up the user's location and fetches the stations around it.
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

    func isFavorite(_ station: MVGKit.Station) -> Bool {
        settings.favoriteStations[station.globalId] != nil
    }

    func toggleFavorite(_ station: MVGKit.Station) {
        if isFavorite(station) {
            settings.favoriteStations.removeValue(forKey: station.globalId)
        } else {
            settings.favoriteStations[station.globalId] = station.name
        }
    }
}
