//
//  ViewModel.swift
//  mvg-mac
//
//  Created by Josef Schmid on 05.12.26.
//

import Foundation
import Observation
import MVGKit
import CoreLocation

@MainActor
@Observable
final class StationViewModel {
    
    private var mustUpdateLocation = true
    
    private(set) var selectedStationName = "Sendlinger Tor"
    private(set) var selectedStationGlobalId = "de:09162:130"
    private(set) var selectedStationTransportTypes: Set<MVGKit.TransportType> =  [.ubahn, .bus, .tram]
    
    private(set) var departures : [MVGKit.Departure] = []
    
    // query params
    var limitMinutes : Int = 10
    private(set) var allowedTransportTypes: Set<MVGKit.TransportType> = [.ubahn, .bus, .tram, .sbahn]
    
    // other
    private(set) var nearbyStations: [MVGKit.Station] = []
    
    // visual filters
    private(set) var mvgKitLabelFilter : String = ""
    private(set) var mvgKitDestinationFilter : String = ""

    // communication
    private(set) var loading: Bool = false
    private(set) var error: Bool = false
    private(set) var fetchTime : Date = Date()

    public func selectLimit(newLimit: Int) async {
        limitMinutes = newLimit
        await updateDepartures()
    }
    
    public func toggleTransportType(transportType: TransportType) async {
        if allowedTransportTypes.count == 4 {
            allowedTransportTypes = [transportType]
        }
        else if allowedTransportTypes.count == 1 && allowedTransportTypes.contains(transportType) {
            allowedTransportTypes = [.ubahn, .bus, .tram, .sbahn]
        }
        else if allowedTransportTypes.contains(transportType) {
            
            allowedTransportTypes.remove(transportType)
        }
        else {
            allowedTransportTypes.insert(transportType)
        }
        resetVisualFilters()
        await updateDepartures()
    }
    
    public func selectVisualFilter(labelFilter: String, destinationFilter: String = "") {
        mvgKitLabelFilter = labelFilter
        mvgKitDestinationFilter = destinationFilter
    }
    
    public func resetVisualFilters() {
        mvgKitLabelFilter = ""
        mvgKitDestinationFilter = ""
    }
    
    
    // fetching related functions
    
    func updateDepartures() async {
        loading = true
        defer { loading = false }
        
        if mustUpdateLocation {
            await updateStationFromLocation()
            return
        }
        
        do {
            departures = try await MVGKit.getDeparturesFromStation(
                globalId: selectedStationGlobalId,
                limit: limitMinutes,
                ttypes: allowedTransportTypes
            )
            fetchTime = Date()
        } catch {
            print("error")
        }
    }
    
    func updateStationFromLocation() async {
        do {
            guard let location = try await getLocation() else {
                print("error")
                return
            }
            
            let stations = try await MVGKit.getNearbyStations(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
            
            var selectNextStation: MVGKit.Station = stations.first!

            let favoriteStations = AppSettings.shared.favoriteStations
            for station in stations {
                if favoriteStations[station.globalId] != nil {
                    selectNextStation = station
                    break
                }
            }
            
            mustUpdateLocation = false
            
            await selectStation(globalId: selectNextStation.globalId, name: selectNextStation.name)
            
            nearbyStations = stations
            
        } catch {
            print("error")
        }

    }
    
    public func selectStation(globalId: String, name: String) async {
        do {
            let lines = try await MVGKit.getLinesFromStation(globalId: globalId)
            
            selectedStationName = name
            selectedStationGlobalId = globalId
            selectedStationTransportTypes = Set(lines.map({ line in
                if line.transportType == .regionalBus {
                    return .bus
                } else {
                    return line.transportType
                }
            }))
            
            await updateDepartures()
        } catch {
            print("error")
        }

    }
    
}

func getLocation() async throws -> CLLocation? {

    print("Requesting location")

    for try await update in CLLocationUpdate.liveUpdates() {

        print("Received location update")
        print("Authorization denied:", update.authorizationDenied)
        print("Location unavailable:", update.locationUnavailable)
        print("Task cancelled:", Task.isCancelled)

        if update.authorizationDenied {
            return nil
        }

        if let location = update.location {
            print("Location received")
            return location
        }
    }

    print("Location stream ended. Cancelled:", Task.isCancelled)

    return nil
}

