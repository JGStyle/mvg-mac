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

    let res2 = try await getDeparturesFromStation(globalId: "de:09162:130", includeBus: false)
    print(res2)

    let res3 = try await getLinesFromStation(globalId: "de:09162:130")
    print(res3)
}

