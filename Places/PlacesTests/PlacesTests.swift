//
//  PlacesTests.swift
//  PlacesTests
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation
import Testing
@testable import Places

struct LocationDecodingTests {
    @Test func decodesLocationsAndMissingName() throws {
        let json = Data("""
        { "locations": [
            { "name": "Amsterdam", "lat": 52.3547498, "long": 4.8339215 },
            { "lat": 40.4380638, "long": -3.7495758 }
        ] }
        """.utf8)

        let locations = try JSONDecoder().decode(LocationsResponse.self, from: json).locations

        #expect(locations.count == 2)
        #expect(locations[0].name == "Amsterdam")
        #expect(locations[0].latitude == 52.3547498)
        #expect(locations[0].longitude == 4.8339215)
        #expect(locations[1].name == nil)
        #expect(locations[1].displayName == "40.4381, -3.7496")
    }
}

struct WikipediaDeepLinkTests {
    @Test func buildsPlacesURL() {
        let url = WikipediaDeepLink.placesURL(latitude: 52.3547498, longitude: 4.8339215)
        #expect(url?.absoluteString == "wikipedia://places?lat=52.3547498&lon=4.8339215")
    }

    @Test(arguments: zip([91.0, -91, 0, 0, .nan], [0.0, 0, 181, -181, 0]))
    func rejectsInvalidCoordinates(latitude: Double, longitude: Double) {
        #expect(WikipediaDeepLink.placesURL(latitude: latitude, longitude: longitude) == nil)
    }
}
