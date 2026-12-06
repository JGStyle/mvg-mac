import Foundation

public struct Station: Codable, CustomStringConvertible {
    public let globalId: String
    public let name: String
    public let place: String
    public let latitude: Double
    public let longitude: Double
    public let tariffZones: String
    public let aliases: String
    public let divaId: Int
    public let hasZoomData: Bool
    public let distanceInMeters: Int
    public let beacons: [String]?

    public var description: String {
        "\(name) (\(globalId))"
    }
}

public struct Departure: Codable, Identifiable, CustomStringConvertible {
    public let plannedDepartureTime: Date
    public let realtime: Bool
    public let realtimeDepartureTime: Date
    public let transportType: TransportType
    public let label: String
    public let divaId: String
    public let network: String
    public let trainType: String
    public let destination: String
    public let cancelled: Bool
    public let sev: Bool
    public let platform: Int?
    public let platformChange: Bool?
    // public let messages: [String] ?
    // public let infos: [String]?
    public let bannerHash: String
    public let occupancy: String
    public let stationGlobalId: String
    public let stopPointGlobalId: String
    public let lineId: String
    public let tripCode: Int

    // remove when no longer needed
    public init(
        plannedDepartureTime: Date,
        realtime: Bool,
        realtimeDepartureTime: Date,
        transportType: TransportType,
        label: String,
        divaId: String,
        network: String,
        trainType: String,
        destination: String,
        cancelled: Bool,
        sev: Bool,
        platform: Int?,
        platformChange: Bool?,
        bannerHash: String,
        occupancy: String,
        stationGlobalId: String,
        stopPointGlobalId: String,
        lineId: String,
        tripCode: Int
    ) {
        self.plannedDepartureTime = plannedDepartureTime
        self.realtime = realtime
        self.realtimeDepartureTime = realtimeDepartureTime
        self.transportType = transportType
        self.label = label
        self.divaId = divaId
        self.network = network
        self.trainType = trainType
        self.destination = destination
        self.cancelled = cancelled
        self.sev = sev
        self.platform = platform
        self.platformChange = platformChange
        self.bannerHash = bannerHash
        self.occupancy = occupancy
        self.stationGlobalId = stationGlobalId
        self.stopPointGlobalId = stopPointGlobalId
        self.lineId = lineId
        self.tripCode = tripCode
    }

    public var id: String { "\(lineId)-\(stationGlobalId)-\(realtimeDepartureTime.description)" }

    public var description: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"

        return "\(formatter.string(from: plannedDepartureTime)) \(label)->\(destination)"
    }
}

public enum TransportType: String, Codable {
    case ubahn = "UBAHN"
    case tram = "TRAM"
    case sbahn = "SBAHN"
    case bus = "BUS"
    case regionalBus = "REGIONAL_BUS"
    case bahn = "BAHN"
}

public struct Line: Codable, CustomStringConvertible {
    public let label: String
    public let transportType: TransportType
    public let trainType: String?
    public let divaId: String
    public let network: String
    public let sev: Bool
    public var description: String { "\(label) (\(transportType))" }
}


public struct MessageLink: Codable {
    public let text: String
    public let url: String
}

public struct MessagePublicationDuration: Codable {
    public let from: Date
    public let to: Date
}

public struct Message: Codable {
    public let title: String
    public let description: String
    public let publication: Date
    public let publicationDuration: MessagePublicationDuration
    public let validFrom: Date
    public let validTo: Date
    public let type: String
    public let lines: [Line]
    public let links: [MessageLink]
    public let stationGlobalIds: [String]
    public let eventTypes: [String]
}
