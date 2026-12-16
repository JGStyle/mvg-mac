//
//  StationSearchPicker.swift
//  mvg-mac
//

import SwiftUI
import MVGKit

struct StationSearchPicker: View {
    var excludedGlobalIds: Set<String> = []
    var onSelect: (MVGKit.StationSearchResult) -> Void

    @State private var query = ""
    @State private var results: [MVGKit.StationSearchResult] = []
    @State private var resultsQuery = ""
    @State private var searchFailed = false
    @FocusState private var fieldFocused: Bool

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(spacing: 8) {
            TextField("Search station", text: $query)
                .textFieldStyle(.roundedBorder)
                .focused($fieldFocused)
                .onSubmit(selectFirstResult)

            resultList
                .frame(height: 200)
        }
        .padding(10)
        .frame(width: 280)
        .onAppear { fieldFocused = true }
        .task(id: trimmedQuery) { await search(trimmedQuery) }
    }

    @ViewBuilder
    private var resultList: some View {
        if trimmedQuery.isEmpty {
            placeholder("Type a station name")
        } else if searchFailed && resultsQuery == trimmedQuery {
            placeholder("Search failed")
        } else if results.isEmpty {
            if resultsQuery != trimmedQuery {
                ProgressView().controlSize(.small)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                placeholder("No stations found")
            }
        } else {
            List(results, id: \.globalId) { station in
                resultRow(station)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func resultRow(_ station: MVGKit.StationSearchResult) -> some View {
        let alreadyAdded = excludedGlobalIds.contains(station.globalId)

        return Button {
            onSelect(station)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(station.name)
                    Text(station.place)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if alreadyAdded {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(alreadyAdded)
    }

    private func placeholder(_ text: String) -> some View {
        Text(text)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func search(_ text: String) async {
        guard !text.isEmpty else {
            results = []
            resultsQuery = ""
            searchFailed = false
            return
        }

        // Debounce: the task is cancelled when the query changes again.
        try? await Task.sleep(for: .milliseconds(250))
        guard !Task.isCancelled else { return }

        do {
            let found = try await MVGKit.searchStations(query: text)
            guard !Task.isCancelled else { return }
            results = found
            resultsQuery = text
            searchFailed = false
        } catch {
            guard !Task.isCancelled else { return }
            results = []
            resultsQuery = text
            searchFailed = true
        }
    }

    private func selectFirstResult() {
        guard resultsQuery == trimmedQuery else { return }
        guard let first = results.first(where: { !excludedGlobalIds.contains($0.globalId) }) else { return }
        onSelect(first)
    }
}

#Preview {
    StationSearchPicker { print($0) }
}
