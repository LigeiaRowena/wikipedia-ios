//
//  CustomLocationInput.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation

/// Validates free-text coordinates typed by the user
struct CustomLocationInput {
    var latitudeText = ""
    var longitudeText = ""

    var latitude: Double? {
        Self.parse(latitudeText, in: -90...90)
    }
    
    var longitude: Double? {
        Self.parse(longitudeText, in: -180...180)
    }

    var isLatitudeInvalid: Bool {
        !latitudeText.isEmpty && latitude == nil
    }
    
    var isLongitudeInvalid: Bool {
        !longitudeText.isEmpty && longitude == nil
    }

    var wikipediaURL: URL? {
        guard let latitude, let longitude else { return nil }
        return WikipediaDeepLink.placesURL(latitude: latitude, longitude: longitude)
    }

    /// Parses String coordinates to Double
    static func parse(_ text: String, in range: ClosedRange<Double>) -> Double? {
        let normalized = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), range.contains(value) else { return nil }
        return value
    }
}
