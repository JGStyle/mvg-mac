//
//  AppSettingsView.swift
//  mvg-mac
//
//  Created by Josef Schmid on 13.12.26.
//

import SwiftUI
import MVGKit

@available(macOS 26.0, *)
struct AppSettingsView: View {
    @Bindable var settings: AppSettings = AppSettings.shared

    @State private var selectedPage: Page = .general
    @State private var selectedFavoriteId: String?
    @State private var showingStationPicker = false

    private enum Page: String, CaseIterable {
        case general = "General"
        case about = "About"

        var symbol: String {
            switch self {
            case .general: "gearshape"
            case .about: "info.circle"
            }
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                ForEach(Page.allCases, id: \.self) { page in
                    pageButton(page)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 4)

            Divider()

            Group {
                switch selectedPage {
                case .general:
                    generalSettings
                case .about:
                    aboutContent
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .topLeading
            )
            .padding(20)
        }
        .frame(width: 300)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func pageButton(_ page: Page) -> some View {
        let isSelected = selectedPage == page

        Button {
            selectedPage = page
        } label: {
            VStack(spacing: 0) {
                Image(systemName: page.symbol)
                    .font(.system(size: 22))

                Text(page.rawValue)
                    .font(.caption)
                    .foregroundStyle(isSelected ? Color.blue : Color.primary)
            }
            .frame(width: 50, height: 44)
            .contentShape(RoundedRectangle(cornerRadius: 12))
            .glassEffect(
                isSelected ? .regular : .identity,
                in: .rect(cornerRadius: 12)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    
    private var generalSettings: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Toggle("Launch at login", isOn: $settings.autoStart)

                Text("Automatically launch the app when you log into your mac")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Favorite stations")

                favoriteStationsEditor
            }

            Text("A favorite station will be picked automatically if it is within 500m of distance")
                .foregroundStyle(.secondary)
        }
    }

    private var favoriteStationsEditor: some View {
        VStack(spacing: 0) {
            List(selection: $selectedFavoriteId) {
                ForEach(
                    settings.favoriteStations.keys.sorted(),
                    id: \.self
                ) { id in
                    Text(settings.favoriteStations[id] ?? "")
                        .tag(id)
                }
            }
            .listStyle(.plain)
            .frame(height: 130)

            Divider()

            HStack(spacing: 0) {
                Button {
                    showingStationPicker = true
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 28, height: 24)
                        .contentShape(Rectangle())
                }
                .popover(isPresented: $showingStationPicker, arrowEdge: .bottom) {
                    StationSearchPicker(
                        excludedGlobalIds: Set(settings.favoriteStations.keys)
                    ) { station in
                        settings.favoriteStations[station.globalId] = station.name
                        selectedFavoriteId = station.globalId
                        showingStationPicker = false
                    }
                }
                .help("Add favorite station")
                .accessibilityLabel("Add favorite station")

                Divider()
                    .frame(height: 16)

                Button {
                    guard let id = selectedFavoriteId else { return }
                    settings.favoriteStations.removeValue(forKey: id)
                    selectedFavoriteId = nil
                } label: {
                    Image(systemName: "minus")
                        .frame(width: 28, height: 24)
                        .contentShape(Rectangle())
                }
                .disabled(
                    selectedFavoriteId.map {
                        settings.favoriteStations[$0] == nil
                    } ?? true
                )
                .help("Remove selected station")
                .accessibilityLabel("Remove selected station")

                Spacer(minLength: 0)
            }
            .buttonStyle(.borderless)
            .background(.bar)
        }
        .background(.background)
        .overlay {
            Rectangle()
                .strokeBorder(.separator, lineWidth: 1)
        }
    }

    private var aboutContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("mvg-mac")
                .font(.title2)
                .bold()

            Text("2026")
                .foregroundStyle(.secondary)

            Text("Made with <3 in Munich by [Josef Schmid](https://jgs.dev)")
                .foregroundStyle(.secondary)

            Text("All live data comes directly from [MVG](https://www.mvg.de).")
                .foregroundStyle(.secondary)

            Text("No location data is stored or shared with anyone.")
                .foregroundStyle(.secondary)
            
            Link(
                "Open Source",
                destination: URL(string: "https://github.com")!
            )
            .buttonStyle(.link)
            
            Text("\(Bundle.main.appVersion) (\(Bundle.main.buildNumber))")
                .foregroundStyle(.secondary)
        }
    }
}

extension Bundle {
    var appVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    }
    var buildNumber: String {
        infoDictionary?["CFBundleVersion"] as? String ?? "?"
    }
}

#Preview {
    AppSettingsView()
}
