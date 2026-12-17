//
//  StationView.swift
//  mvg-mac
//
//  Created by Josef Schmid on 05.12.26.
//

import SwiftUI
import AppKit
import Playgrounds
import MVGKit

struct StationView: View {
     
    @Bindable var model: StationViewModel
    
    private var calendar = Calendar.current
    private var minuteFormatter = DateFormatter()
    private var exactTimeFormatter = DateFormatter()
    
    @Environment(\.openWindow) private var openWindow
    
    @State private var showControls = false
    @State private var showStationPicker = false
    
    init(model: StationViewModel) {
        self.model = model
        self.minuteFormatter.dateFormat = "mm"
        self.exactTimeFormatter.dateFormat = "HH:mm:ss"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ProgressBarView(loading: model.loading)
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .bottom, spacing: 3) {
                        VStack(alignment: .leading, spacing: 0) {
                            
                            HStack (spacing: 2) {
                                Text(exactTimeFormatter.string(from: model.fetchTime))
                                    .foregroundStyle(.secondary)
                                
                                Button(action: {
                                    openWindow(id: "settings")
                                    NSApp.activate()
                                }, label: {
                                    Image(systemName: "gearshape.circle.fill")
                                        .foregroundStyle(.secondary)
                                        .opacity(showControls ? 1 : 0)
                                        .animation(.easeInOut(duration: 0.15), value: showControls)
                                })
                                .buttonStyle(.plain)
                                .help("Settings")
                                
                                Button(action: {
                                    NSApplication.shared.terminate(nil)
                                }, label: {
                                    Image(systemName: "power.circle.fill")
                                        .foregroundStyle(.secondary)
                                        .opacity(showControls ? 1 : 0)
                                        .animation(.easeInOut(duration: 0.15), value: showControls)
                                })
                                .buttonStyle(.plain)
                                .help("Quit")
                                .keyboardShortcut("q")

                            }
                            .offset(y:1)

                            HStack(spacing: 2) {
                                Text(model.selectedStationName)
                                    .font(.system(size: 21))
                                    .bold()
                                    .lineLimit(1)
                                    .truncationMode(.tail)
                                    .frame(maxWidth: 140, alignment: .leading)
                                    .fixedSize()
                                Button(action: {
                                    showStationPicker = true
                                }, label: {
                                    Image(systemName: "chevron.up.chevron.down")
                                        .bold()
                                })
                                .buttonStyle(.plain)
                                .popover(isPresented: $showStationPicker, content: {
                                    StationSearchPicker(onSelect: { selection in
                                        Task {
                                            await model.selectStation(globalId: selection.globalId, name: selection.name)
                                            showStationPicker = false
                                        }
                                    })
                                })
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
                .onHover(perform: {
                    showControls = $0
                })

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
                                Text(" " + model.mvgKitDestinationFilter.prefix(2))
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
                                            .lineLimit(nil)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .buttonStyle(.plain)
                                    HStack(spacing: 0) {
                                        Text("'" + minuteFormatter.string(from: departure.realtimeDepartureTime))
                                            .font(.system(size: 15).monospacedDigit())
                                            .bold()
                                            .foregroundStyle(departure.delayMinutes >= 1 ? .red : .primary)
                                            .strikethrough(departure.cancelled)
                                            .fixedSize()
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(.easeInOut(duration: 0.5), value:model.departures.map(\.id))
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 15)),
                        removal: .opacity
                    )
                )
            }
            .frame(maxWidth:.infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.bottom)
            .padding(.top, 10)
            .task {
                while !Task.isCancelled {
                    await model.updateDepartures()
                    try? await Task.sleep(for: .seconds(10))
                }
            }
        }
    }
}

#Preview {
    StationView(model: StationViewModel())
        .frame(width:300, height: 500)
}
