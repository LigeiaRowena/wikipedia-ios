//
//  LocationsService.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation

protocol LocationsProviding: Sendable {
    func fetchLocations() async throws -> [Location]
}

struct RemoteLocationsService: LocationsProviding {
    static let defaultURL = URL(string: "https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json")!

    private let url: URL
    private let session: URLSession

    init(url: URL = Self.defaultURL, session: URLSession = .shared) {
        self.url = url
        self.session = session
    }

    /// Fetches locations from the remote JSON feed in asynchronous way
    func fetchLocations() async throws -> [Location] {
        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse, (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(LocationsResponse.self, from: data).locations
    }
}
