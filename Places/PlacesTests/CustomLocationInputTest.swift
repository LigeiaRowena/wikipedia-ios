//
//  CustomLocationInputTest.swift
//  PlacesTests
//
//  Created by Francesca Corsini on 08/12/2026.
//

import Foundation
import Testing
@testable import Places

struct CustomLocationInputTests {
    @Test(arguments: ["52.35", "52,35", " 52.35 "])
    func parsesLatitudeWithDotOrComma(text: String) {
        #expect(CustomLocationInput.parse(text, in: -90...90) == 52.35)
    }

    @Test(arguments: ["", "abc", "91", "-90.1", "nan", "inf"])
    func rejectsInvalidLatitude(text: String) {
        #expect(CustomLocationInput.parse(text, in: -90...90) == nil)
    }

    @Test func validInputBuildsWikipediaURL() {
        let input = CustomLocationInput(latitudeText: "40.4380638", longitudeText: "-3.7495758")
        #expect(input.wikipediaURL?.absoluteString == "wikipedia://places?lat=40.4380638&lon=-3.7495758")
    }

    @Test func emptyInputIsNotFlaggedAsInvalid() {
        let input = CustomLocationInput()
        #expect(!input.isLatitudeInvalid)
        #expect(!input.isLongitudeInvalid)
        #expect(input.wikipediaURL == nil)
    }

    @Test func outOfRangeLongitudeIsFlagged() {
        let input = CustomLocationInput(latitudeText: "10", longitudeText: "200")
        #expect(input.isLongitudeInvalid)
        #expect(input.wikipediaURL == nil)
    }
}
