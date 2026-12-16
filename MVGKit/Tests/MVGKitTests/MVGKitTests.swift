import Testing
@testable import MVGKit

func getCurrentCoordinates() -> (Double, Double) {
    return (48.1340, 11.5671)
}

@Test func nearbyStationsTest() async throws {
    // #expect(...)

    // let res : [Station] = try await getNearbyStations()
    // print(res)
    // print("\n")

    let res2 = try await getDeparturesFromStation(globalId: "de:09162:130", ttypes: [.ubahn, .sbahn, .tram])
    print(res2)

    let res3 = try await getLinesFromStation(globalId: "de:09162:130")
    print(res3)
}

@Test func searchStationsTest() async throws {
    let results = try await searchStations(query: "Münchner Freiheit")

    #expect(!results.isEmpty)
    let station = try #require(results.first { $0.globalId == "de:09162:500" })
    #expect(station.name == "Münchner Freiheit")
    #expect(station.transportTypes.contains(.ubahn))
}
