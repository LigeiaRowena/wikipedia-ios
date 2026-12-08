//
//  Location.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation

struct LocationsResponse: Decodable, Sendable {
    let locations: [Location]
}

struct Location: Decodable, Hashable, Identifiable, Sendable {
    let name: String?
    let latitude: Double
    let longitude: Double

    var id: String { "\(latitude),\(longitude)" }
    
    var coordinates: String {
        let format = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(4))
        return "\(latitude.formatted(format)), \(longitude.formatted(format))"
    }

    /// The name if any, or the coordinates when the feed has no name for this location
    var displayName: String {
        name ?? String(format: "%.4f, %.4f", latitude, longitude)
    }

    enum CodingKeys: String, CodingKey {
        case name
        case latitude = "lat"
        case longitude = "long"
    }
}
