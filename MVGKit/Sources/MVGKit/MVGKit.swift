import Foundation

let url_base : String = "https://www.mvg.de/api/bgw-pt/v3"

public func getNearbyStations(latitude: Double, longitude: Double) async throws -> [Station] {
    let endpoint : URL = URL(string: url_base + "/stations/nearby?latitude=\(latitude)&longitude=\(longitude)")!

    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)

    return try JSONDecoder().decode([Station].self, from: data)
}


public func getDeparturesFromStation(globalId: String, limit: Int = 10, ttypes:Set<TransportType> = [.ubahn, .bus, .tram, .sbahn]) async throws -> [Departure] {

    if ttypes.count == 0 {
        print("faulty request")
    }

    let transportTypes: String = ttypes.map(\.rawValue).sorted().joined(separator: ",")

    let endpoint : URL = URL(string: url_base + "/departures?globalId=\(globalId)&limit=\(limit)&transportTypes=\(transportTypes)")!
    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)
    print("\n\n response data \(data)\n")

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .millisecondsSince1970

    return try decoder.decode([Departure].self, from: data)

}


public func getLinesFromStation(globalId: String) async throws -> [Line] {

    let endpoint : URL = URL(string: url_base + "/lines/\(globalId)")!
    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)
    print("\n\n response data \(data)\n")

    return try JSONDecoder().decode([Line].self, from: data)
}

public func getMessages() async throws {
    let endpoint : URL = URL(string: url_base + "/messages")!
    print("asking \(endpoint)")

    let (data, _) = try await URLSession.shared.data(from: endpoint)
    print("\n\n response messages \(data)\n")
}



// https://www.mvg.de/api/bgw-pt/v3/locations?query=h&locationTypes=STATION








