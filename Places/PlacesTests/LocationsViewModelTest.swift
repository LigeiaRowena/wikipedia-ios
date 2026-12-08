//
//  LocationsViewModelTest.swift
//  PlacesTests
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation
import Testing
@testable import Places

struct MockLocationsProvider: LocationsProviding {
    let result: Result<[Location], any Error>

    func fetchLocations() async throws -> [Location] {
        try result.get()
    }
}

@MainActor
struct LocationsViewModelTests {
    @Test func initialStateIsIdle() {
        let viewModel = LocationsViewModel(provider: MockLocationsProvider(result: .success([])))
        #expect(viewModel.state == .idle)
    }

    @Test func loadSuccessPublishesLocations() async {
        let amsterdam = Location(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215)
        let viewModel = LocationsViewModel(provider: MockLocationsProvider(result: .success([amsterdam])))

        await viewModel.load()

        #expect(viewModel.state == .loaded([amsterdam]))
    }

    @Test func loadFailurePublishesError() async {
        let viewModel = LocationsViewModel(provider: MockLocationsProvider(result: .failure(URLError(.notConnectedToInternet))))

        await viewModel.load()

        guard case .failed = viewModel.state else {
            Issue.record("Expected .failed, got \(viewModel.state)")
            return
        }
    }
    
    @Test func cancellationResetsToIdle() async {
        let viewModel = LocationsViewModel(provider: MockLocationsProvider(result: .failure(CancellationError())))
        await viewModel.load()
        #expect(viewModel.state == .idle)
    }
}
