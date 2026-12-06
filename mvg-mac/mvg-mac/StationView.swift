import SwiftUI
import Playgrounds
import MVGKit

struct StationView: View {
     
    @Bindable var model: StationViewModel
    
    private var calendar = Calendar.current
    private var minuteFormatter = DateFormatter()
    private var exactTimeFormatter = DateFormatter()
    
    init() {
        self.model = StationViewModel()
        self.minuteFormatter.dateFormat = "mm"
        self.exactTimeFormatter.dateFormat = "HH:mm:ss"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(model.loading ? .blue : .clear)
                .frame(height: 2)
                .padding(0)
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .bottom, spacing: 3) {
                        VStack(alignment: .leading, spacing: 0) {
                            
                            HStack (spacing: 2) {
                                Text(exactTimeFormatter.string(from: model.fetchTime))
                                    .foregroundStyle(.secondary)
//                                if (model.loading) {
//                                    ProgressView()
//                                        .controlSize(.small)
//                                }
                            }
                            .offset(y:1)

                            HStack(spacing: 4) {
                                Text(model.selectedStationName)
                                    .font(.system(size: 21))
                                    .bold()
                                    .fixedSize()
//                                Image(systemName: "chevron.up.chevron.down")
//                                    .bold()
                            }
                        }

                        Spacer()

                        StationTTLogoViewLinear(
                            transportTypes: Array(model.selectedStationTransportTypes)
                        )
                        .padding(.bottom, 4)
                    }

                    ScrollView(.horizontal) {
                        HStack(spacing: 7) {
                            ForEach(model.nearbyStations, id: \.globalId) { station in
                                if (station.globalId != model.selectedStationGlobalId) {
                                    Button(action: {
                                        Task {
                                            await model.selectStation(globalId: station.globalId, name: station.name)
                                        }
                                    }) {
                                        Text("\(station.name)")
                                    }
                                    .buttonStyle(.link)
                                }
                            }
                        }
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    .scrollIndicators(.hidden)
                    .fixedSize(horizontal: false, vertical: true)
                    .clipped()
                    .padding(.bottom, 5)
                    .offset(y: -1)

                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                
                HStack {
                    HStack {
                        let ttOptions : [TransportType] = [.ubahn, .bus, .tram, .sbahn]
                        ForEach(ttOptions, id: \.self) { tt in
                            Button(action: {
                                Task {
                                    await model.toggleTransportType(transportType: tt)
                                }
                            }) {
                                Text(tt.rawValue.prefix(1)).bold(model.allowedTransportTypes.contains(tt))
                            }
                                .buttonStyle(.borderless)
                        }
                    }

                    Spacer()
                    Button {
                        model.resetVisualFilters()
                    } label: {
                        HStack(spacing:0) {
                            Text(model.mvgKitLabelFilter)
                                .bold()
                            if model.mvgKitDestinationFilter != "" {
                                Text(":" + model.mvgKitDestinationFilter.prefix(2))
                                    .bold()
                            }
                        }
                    }
                    .buttonStyle(.borderless)
                    Spacer()

                    HStack {
                        
                        ForEach([10, 20, 30], id:\.self) { limit in
                            Button(action: {
                                Task {
                                    await model.selectLimit(newLimit:limit)
                                }
                            }) {
                                Text("\(limit)").bold(model.limitMinutes == limit)
                            }
                                .buttonStyle(.borderless)
                                .frame(width: 18)
                        }
                    }
                }
                .padding(.top, 2)
                .padding(.bottom, 6)
                
                Grid(alignment: .leading, horizontalSpacing: 1.0, verticalSpacing: 10.0) {
                    ForEach(model.departures) { departure in
                        if model.mvgKitLabelFilter == "" || departure.label == model.mvgKitLabelFilter {
                            if model.mvgKitDestinationFilter == "" || departure.destination == model.mvgKitDestinationFilter {
                                GridRow {
                                    Button {
                                        if model.mvgKitLabelFilter == departure.label {
                                            model.resetVisualFilters()
                                        } else {
                                            model.selectVisualFilter(labelFilter: departure.label)
                                        }
                                    } label: {
                                        TransportLabelView(label: departure.label, transportType: departure.transportType)
                                            .scaleEffect(0.90, anchor: .leading)
                                            .gridColumnAlignment(.leading)
                                    }
                                    .buttonStyle(.plain)
                                    Button {
                                        if model.mvgKitDestinationFilter == departure.destination {
                                            model.resetVisualFilters()
                                        } else {
                                            model.selectVisualFilter(labelFilter: departure.label, destinationFilter: departure.destination)
                                        }
                                    } label : {
                                        Text(departure.destination)
                                            .font(.system(size: 16))
                                    }
                                    .buttonStyle(.plain)
                                    Spacer()
                                    Text("'" + minuteFormatter.string(from: departure.realtimeDepartureTime))
                                        .font(.system(size: 15).monospacedDigit())
                                        .bold()
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth:.infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.bottom)
            .padding(.top, 10)
            .onAppear {
                Task {
                    await model.updateDepartures()
                }
            }
        }
    }
}

extension StationView {
    static var mockDepartures: [MVGKit.Departure] {
        let now = Date()

        func mock(_ minutes: Double, _ transportType: MVGKit.TransportType, _ label: String, _ destination: String, trip: Int) -> MVGKit.Departure {
            let time = now.addingTimeInterval(minutes * 60)
            return MVGKit.Departure(
                plannedDepartureTime: time,
                realtime: true,
                realtimeDepartureTime: time,
                transportType: transportType,
                label: label,
                divaId: "mock-\(label)",
                network: "swm",
                trainType: "",
                destination: destination,
                cancelled: false,
                sev: false,
                platform: nil,
                platformChange: nil,
                bannerHash: "",
                occupancy: "LOW",
                stationGlobalId: "de:09162:130",
                stopPointGlobalId: "de:09162:130:1:1",
                lineId: "mock-\(label)-\(trip)",
                tripCode: trip
            )
        }

        return [
            mock(2, .ubahn, "U2", "Messestadt Ost", trip: 1),
            mock(4, .bus, "154", "Arabellapark", trip: 2),
            mock(6, .ubahn, "U2", "Feldmoching", trip: 3),
            mock(9, .tram, "27", "Sendlinger Tor", trip: 4),
            mock(12, .bus, "100", "Ostbahnhof", trip: 5),
        ]
    }
}

#Preview {
    StationView()
        .frame(width:300, height: 500)

}
