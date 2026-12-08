//
//  LocationsViewModel.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class LocationsViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded([Location])
        case failed(String)
    }

    private(set) var state: State = .idle
    private let provider: LocationsProviding

    init(provider: LocationsProviding = RemoteLocationsService()) {
        self.provider = provider
    }

    func load() async {
        state = .loading
        do {
            state = .loaded(try await provider.fetchLocations())
        } catch is CancellationError {
            state = .idle
        } catch let error as URLError where error.code == .cancelled {
            state = .idle
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
