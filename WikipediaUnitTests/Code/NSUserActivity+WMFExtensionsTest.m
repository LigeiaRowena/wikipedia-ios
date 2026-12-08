#import <XCTest/XCTest.h>
#import "NSUserActivity+WMFExtensions.h"

@interface NSUserActivity_WMFExtensions_wmf_activityForWikipediaScheme_Test : XCTestCase
@end

@implementation NSUserActivity_WMFExtensions_wmf_activityForWikipediaScheme_Test

- (void)testURLWithoutWikipediaSchemeReturnsNil {
    NSURL *url = [NSURL URLWithString:@"http://www.foo.com"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertNil(activity);
}

- (void)testInvalidArticleURLReturnsNil {
    NSURL *url = [NSURL URLWithString:@"wikipedia://en.wikipedia.org/Foo"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertNil(activity);
}

- (void)testArticleURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://en.wikipedia.org/wiki/Foo"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeLink);
    XCTAssertEqualObjects(activity.webpageURL.absoluteString, @"https://en.wikipedia.org/wiki/Foo");
}

// Existing links and activities use "explore", so it must keep opening Home.
- (void)testLegacyExploreURLOpensHome {
    NSURL *url = [NSURL URLWithString:@"wikipedia://explore"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeHome);
}

- (void)testHomeURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://home"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeHome);
}

- (void)testSavedURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://saved"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeSavedPages);
}

- (void)testSearchURL {
    NSURL *url = [NSURL URLWithString:@"wikipedia://en.wikipedia.org/w/index.php?search=dog"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypeLink);
    XCTAssertEqualObjects(activity.webpageURL.absoluteString,
                          @"https://en.wikipedia.org/w/index.php?search=dog&title=Special:Search&fulltext=1");
}

#pragma mark - Places

- (void)testPlacesURLWithoutCoordinatesOpensPlaces {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertNil(activity.wmf_placesLocation);
}

- (void)testPlacesURLWithCoordinates {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?lat=52.3547&lon=4.8339"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    CLLocation *location = activity.wmf_placesLocation;
    XCTAssertNotNil(location);
    XCTAssertEqualWithAccuracy(location.coordinate.latitude, 52.3547, 0.000001);
    XCTAssertEqualWithAccuracy(location.coordinate.longitude, 4.8339, 0.000001);
}

- (void)testPlacesURLAcceptsLongAsLongitudeKey {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?lat=-33.8688&long=151.2093"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqualWithAccuracy(activity.wmf_placesLocation.coordinate.latitude, -33.8688, 0.000001);
    XCTAssertEqualWithAccuracy(activity.wmf_placesLocation.coordinate.longitude, 151.2093, 0.000001);
}

- (void)testPlacesURLWithNonNumericCoordinatesIgnoresLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?lat=abc&lon=4.8339"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertNil(activity.wmf_placesLocation);
}

- (void)testPlacesURLWithTrailingGarbageIgnoresLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?lat=52.35xyz&lon=4.83"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertNil(activity.wmf_placesLocation);
}

- (void)testPlacesURLWithOutOfRangeCoordinatesIgnoresLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?lat=91&lon=181"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertEqual(activity.wmf_type, WMFUserActivityTypePlaces);
    XCTAssertNil(activity.wmf_placesLocation);
}

- (void)testPlacesURLWithMissingLongitudeIgnoresLocation {
    NSURL *url = [NSURL URLWithString:@"wikipedia://places?lat=52.3547"];
    NSUserActivity *activity = [NSUserActivity wmf_activityForWikipediaScheme:url];
    XCTAssertNil(activity.wmf_placesLocation);
}

@end
