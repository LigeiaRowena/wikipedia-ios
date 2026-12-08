//
//  PlacesAccessibilityUITests.swift
//  PlacesUITests
//
//  Created by Francesca Corsini on 08/12/2026.
//

import XCTest

/// Runs an accessibility audit on LocationsListView and CustomLocationView: generates XCTIssue objects for each issue returned by the audit,
/// and fails the test case by recording each of these issues (available from iOS17)
final class PlacesAccessibilityUITests: XCTestCase {
    @MainActor
    func testLocationsListPassesAccessibilityAudit() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Amsterdam"].waitForExistence(timeout: 10))
        try audit(app)
    }

    @MainActor
    func testCustomLocationPassesAccessibilityAudit() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["Amsterdam"].waitForExistence(timeout: 10)) // wait for loading to finish
        app.buttons["Custom location"].tap()
        let sheetAppeared = app.navigationBars["Custom location"].waitForExistence(timeout: 5)
        XCTAssertTrue(sheetAppeared, "Custom location sheet did not appear")
        XCTAssertTrue(app.textFields["latitudeField"].exists, "Latitude field not found")
        try audit(app)
    }
    
    @MainActor
    private func audit(_ app: XCUIApplication) throws {
        // Contrast and Dynamic Type are skipped
        try app.performAccessibilityAudit(for: XCUIAccessibilityAuditType.all.subtracting([.contrast, .dynamicType]))
    }
}
