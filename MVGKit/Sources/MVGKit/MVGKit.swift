import Foundation

let url_base : String = "https://www.mvg.de/api/bgw-pt/v3"

public func getNearbyStations(latitude: Double, longitude: Double) async throws -> [Station] {
    let endpoint : URL = URL(string: url_base + "/stations/nearby?latitude=\(latitude)&longitude=\(longitude)")!

    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)

    return try JSONDecoder().decode([Station].self, from: data)
}


public func getDeparturesFromStation(globalId: String, limit: Int = 10, includeUBahn : Bool = true, includeTram : Bool = true, includeBus : Bool = true, includeSBahn : Bool = true, includeRegionalBus : Bool = true, includeBahn : Bool = true) async throws -> [Departure] {

    var transportTypes: String = "&transportTypes="

    if (includeUBahn || includeTram || includeBus || includeSBahn || includeRegionalBus || includeBahn) {
        var ttypes : [String] = []
        if (includeUBahn) {
            ttypes.append("UBAHN")
        }
        if (includeTram) {
            ttypes.append("TRAM")
        }
        if (includeBus) {
            ttypes.append("BUS")
        }
        if(includeSBahn) {
            ttypes.append("SBAHN")
        }
        if(includeRegionalBus) {
            ttypes.append("REGIONAL_BUS")
        }
        if(includeBus) {
            ttypes.append("BUS")
        }
        if(includeBahn) {
            ttypes.append("BAHN")
        }
        transportTypes += ttypes.joined(separator: ",")
    }

    let endpoint : URL = URL(string: url_base + "/departures?globalId=\(globalId)&limit=\(limit)\(transportTypes)")!
    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)
    print("\n\n response data \(data)\n")

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .millisecondsSince1970

    return try decoder.decode([Departure].self, from: data)

}


public func getLinesFromStation(globalId: String) async throws -> [Line] {

// connections from station
// /api/bgw-pt/v3/lines/de:09162:130

    let endpoint : URL = URL(string: url_base + "/lines/\(globalId)")!
    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)
    print("\n\n response data \(data)\n")

    return try JSONDecoder().decode([Line].self, from: data)
}











