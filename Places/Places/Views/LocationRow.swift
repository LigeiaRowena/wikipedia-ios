//
//  LocationRow.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import SwiftUI

struct LocationRow: View {
    let location: Location
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(location.name ?? String(localized: "Unnamed location"))
                        .font(.headline)
                    Text(location.coordinates)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(location.name ?? String(localized: "Unnamed location"))
        .accessibilityValue("Latitude \(location.latitude.formatted(.number.precision(.fractionLength(2)))), longitude \(location.longitude.formatted(.number.precision(.fractionLength(2))))")
        .accessibilityHint("Opens this location in Wikipedia Places")
    }
}

#Preview {
    let location = Location(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215)
    LocationRow(location: location) {}
}

