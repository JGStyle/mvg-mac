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
    public let transportType: String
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

    public var id: String { "\(lineId)-\(stationGlobalId)-\(realtimeDepartureTime.description)" }

    public var description: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"

        return "\(formatter.string(from: plannedDepartureTime)) \(label)->\(destination)"
    }
}

public struct Line: Codable, CustomStringConvertible {
    public let label: String
    public let transportType: String
    public let trainType: String
    public let divaId: String
    public let network: String
    public let sev: Bool
    public var description: String { "\(label) (\(transportType))" }
}

