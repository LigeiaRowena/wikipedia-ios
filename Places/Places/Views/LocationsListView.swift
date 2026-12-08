//
//  LocationsListView.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import SwiftUI

struct LocationsListView: View {
    @State private var viewModel = LocationsViewModel()
    @State private var isShowingCustomLocation = false
    @State private var isShowingOpenError = false
    @Environment(\.openURL) private var openURL

    @MainActor
    init(viewModel: LocationsViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? LocationsViewModel())
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Places")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            isShowingCustomLocation = true
                        } label: {
                            Label("Custom location", systemImage: "plus")
                        }
                    }
                }
                .sheet(isPresented: $isShowingCustomLocation) {
                    CustomLocationView(onOpen: open)
                }
                .alert("Can't open Wikipedia", isPresented: $isShowingOpenError) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("Make sure the modified Wikipedia app is installed on this device.")
                }
        }
        .task {
            if viewModel.state == .idle {
                await viewModel.load()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading locations…")
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn't load locations", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Try again") {
                    Task { await viewModel.load() }
                }
            }
        case .loaded(let locations) where locations.isEmpty:
            ContentUnavailableView("No locations", systemImage: "mappin.slash")
        case .loaded(let locations):
            List(locations) { location in
                LocationRow(location: location) {
                    open(WikipediaDeepLink.placesURL(for: location))
                }
            }
        }
    }

    private func open(_ url: URL?) {
        guard let url else {
            isShowingOpenError = true
            return
        }
        openURL(url) { accepted in
            if !accepted {
                isShowingOpenError = true
            }
        }
    }
}
/// Returns a mocked list so the preview doesn't use any network
private struct MockLocationsProvider: LocationsProviding {
    let locations: [Location]

    func fetchLocations() async throws -> [Location] {
        locations
    }
}

#Preview("Loaded") {
    LocationsListView(
        viewModel: LocationsViewModel(
            provider: MockLocationsProvider(locations: [
                Location(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215),
                Location(name: "Mumbai", latitude: 19.0759837, longitude: 72.8776559),
                Location(name: "Copenhagen", latitude: 55.6760968, longitude: 12.5683371),
                Location(name: nil, latitude: 40.4380638, longitude: -3.7495758)
            ])
        )
    )
}

