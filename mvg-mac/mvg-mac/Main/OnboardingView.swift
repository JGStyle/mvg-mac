//
//  OnboardingView.swift
//  mvg-mac
//
//  Created by Josef Schmid on 10.12.26.
//

import Foundation
import SwiftUI
import MVGKit


struct OnboardingView: View {
    // meta
    var model: StationViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var onboardingModel = OnboardingViewModel()
    @State private var carouselPage = 1

    // content
    @State private var locationAccessGranted = false
    @State private var autoStart = true
    @State private var showStationPicker = false

    func completeLocationPage() async {
        async let selectClosest: Void = model.updateStationFromLocation()
        async let loadNearby: Void = onboardingModel.loadNearbyStations()
        _ = await (selectClosest, loadNearby)
        carouselPage += 1
    }

    private var favoriteStationsPage: some View {
        VStack(spacing: 0) {
            Image(systemName: "star")
                .font(.system(size: 60, weight: .regular))
                .frame(width: 70, height: 70)

            Text("Favorite Stations")
                .font(.system(size: 20))
                .bold()
                .padding(.top, 16)

            Text("Pick the stations you use most. You can change them later in Settings.")
                .frame(width: 230, alignment: .leading)
                .padding(.top, 8)

            Group {
                if onboardingModel.nearbyStations.isEmpty {
                    Text(onboardingModel.loadingFailed
                         ? "Couldn't find nearby stations. You can add favorites later in Settings."
                         : "No stations nearby.")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack {
                        List(onboardingModel.nearbyStations, id: \.globalId) { station in
                            Button {
                                onboardingModel.toggleFavorite(station)
                            } label: {
                                HStack {
                                    Image(systemName: onboardingModel.isFavorite(station.globalId) ? "star.fill" : "star")
                                        .foregroundStyle(onboardingModel.isFavorite(station.globalId) ? .yellow : .secondary)
                                    Text(station.name)
                                    Spacer()
                                    Text("\(station.distanceInMeters) m")
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        
                        Button(action: {
                        }, label: {
                            Text("find a different one")
                        })
                            .popover(
                                isPresented: $showStationPicker,
                                content: {StationSearchPicker(onSelect: { stationSearchResult in
                                    onboardingModel.toggleFavorite(stationSearchResult.name, stationGlobalId: stationSearchResult.globalId)
                                })})
                    }
                }
            }
            .frame(width: 250, height: 150)
            .padding(.top, 12)
        }
    }

    var body: some View {
        VStack {
            switch carouselPage {
            case 1:
                OnboardingPage {
                    AnyView(
                        VStack(spacing: 0) {
                            Image(systemName: "location")
                                .font(.system(size: 90, weight: .regular))
                                .frame(width: 100, height: 100)

                            Text("Location Access")
                                .font(.system(size: 20))
                                .bold()
                                .padding(.top, 26)

                            Text("The app uses location data to find the nearest MVG public transport station.")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 8)

                            Text("Location data is only used for this purpose and not stored.")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 4)
                        }
                    )
                } onFinish: {
                    await completeLocationPage()
                }

            case 2:
                OnboardingPage {
                    AnyView(favoriteStationsPage)
                } onFinish: {
                    carouselPage += 1
                }

            case 3:
                OnboardingPage {
                    AnyView(
                        VStack(spacing: 0) {
                            Image(systemName: "restart.circle")
                                .font(.system(size: 90, weight: .regular))
                                .frame(width: 100, height: 100)

                            Toggle("Auto start", isOn: $autoStart)
                                .font(.system(size: 20))
                                .bold()
                                .padding(.top, 26)

                            Text("Automatically start the app when you log in to your mac")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 8)

                            Text("The app does not use any resources when not open.")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 4)
                        }
                    )
                } onFinish: {
                    AppSettings.shared.autoStart = self.autoStart
                    carouselPage += 1
                }

            case 4:
                OnboardingPage (
                    Content: {
                    AnyView(
                        VStack(spacing: 0) {
                            Image(systemName: "lightbulb")
                                .font(.system(size: 90, weight: .regular))
                                .frame(width: 100, height: 100)

                            Text("Useful")
                                .font(.system(size: 20))
                                .bold()
                                .padding(.top, 26)

                            Text("Click on one the Transport letters to filter by transport type")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 8)

                            Text("Select the amount of minutes you want to look ahead")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 4)

                            Text("Click on a line label to filter for that line")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 4)

                            Text("Click on a line destination to filter for that destination&line")
                                .frame(width: 230, alignment: .leading)
                                .padding(.top, 4)
                        }
                    )
                }, isFinalPage: true)

            default:
                Text("Default")
            }
        }
        .padding()
        .frame(width: 300, height: 400)
        .animation(.easeInOut(duration: 0.25), value: carouselPage)
    }
}

struct OnboardingPage: View {
    
    @ViewBuilder var Content: () -> AnyView
    var onFinish: () async -> Void = {}
    @State private var isLoading: Bool = false
    
    @Environment(\.dismissWindow) private var dismissWindow
    
    var isFinalPage : Bool = false
    
    func pageButton() {
        Task {
            isLoading = true
            await onFinish()
            defer { isLoading = false }
            if isFinalPage {
                AppSettings.shared.onboardingComplete = true
                dismissWindow(id: "onboarding")
            }
        }
    }

    var body: some View {
        
        VStack(spacing: 0) {
            Spacer()
            
            Content()

            Spacer()
            Group {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .controlSize(.small)
                } else {
                    Button {
                        pageButton()
                    } label: {
                        Text(isFinalPage ? "Finish" : "Continue")
                    }
                }
            }
            .frame(height: 24)
            .padding(.bottom, 12)
        }
    }
}

#Preview {
    OnboardingView(
        model: StationViewModel(),
    )
}
