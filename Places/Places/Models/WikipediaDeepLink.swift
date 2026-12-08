//
//  WikipediaDeepLink.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation

/// Builds deeplinks from Wikipedia app
enum WikipediaDeepLink {
    /// `wikipedia://places?lat=<latitude>&lon=<longitude>`, or `nil` if the coordinate is out of range
    static func placesURL(latitude: Double, longitude: Double) -> URL? {
        guard (-90...90).contains(latitude), (-180...180).contains(longitude) else {
            return nil
        }
        var components = URLComponents()
        components.scheme = "wikipedia"
        components.host = "places"
        components.queryItems = [
            URLQueryItem(name: "lat", value: String(latitude)),
            URLQueryItem(name: "lon", value: String(longitude))
        ]
        return components.url
    }

    static func placesURL(for location: Location) -> URL? {
        placesURL(latitude: location.latitude, longitude: location.longitude)
    }
}
