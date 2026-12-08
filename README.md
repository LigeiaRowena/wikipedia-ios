# iOS Assignment – Wikipedia Places deep link

This repository is a fork of [wikimedia/wikipedia-ios](https://github.com/wikimedia/wikipedia-ios) (branch `assignment`) with two parts:

1. **Wikipedia app (modified)**: it can be opened directly on the **Places** tab, centered on a location passed by another app.
2. **Places app (new app made with SwiftUI)**: it fetches a list of locations, shows them in a list and opens them in Wikipedia. Users can also enter a custom location.

> The original Wikipedia iOS README is available [upstream](https://github.com/wikimedia/wikipedia-ios#readme).
> To see only the assignment changes, compare this branch with upstream `main`.

## Repository layout

| Path | Content |
|---|---|
| `Wikipedia/`, `WikipediaUnitTests/`, … | Wikipedia iOS app (fork) with the deep link changes |
| `Places/` | The new Places app (`Places.xcodeproj`) |

---

## Part 1 – Wikipedia changes

### Deep link

```
wikipedia://places?lat=<latitude>&lon=<longitude>
```

- Coordinates are in decimal degrees and use `.` as the decimal separator.
- `long` is accepted as an alias of `lon`. This matches the key used in `locations.json`.
- **Valid coordinates:** the app switches to the Places tab in map mode, centers the map on the coordinate (about a 10 km region) and searches for top articles around it. The map is **not** re-centered on the user's current location.
- **Missing or invalid coordinates** (not a number, trailing characters, latitude outside ±90, longitude outside ±180): Places opens with its standard behaviour.
- Existing links keep working unchanged: `wikipedia://places` and `wikipedia://places?WMFArticleURL=…`.

### Changed files

| File | Change |
|---|---|
| `Wikipedia/Code/NSUserActivity+WMFExtensions.h/.m` | Parse `lat`/`lon` in `+wmf_placesActivityWithURL:` and store them in the activity's `userInfo`, keeping the existing `WMFPage` key. New accessor `-wmf_placesLocation`. |
| `Wikipedia/Code/WMFAppViewController.swift` | In the `.places` activity, switch to map mode and call `showLocation(_:)` when the activity carries a location. |
| `Wikipedia/Code/PlacesViewController.swift` | New `showLocation(_:)`: builds a `PlaceSearch` for the given region and disables the next location update re-centering (`panMapToNextLocationUpdate`). |
| `WikipediaUnitTests/Code/NSUserActivity+WMFExtensionsTest.m` | Tests for valid coordinates, the `long` alias, non-numeric values, trailing characters, out-of-range values and missing values. |

### Design notes

- **Reuses the app's existing routing.** The app already handles `wikipedia://places` through `NSUserActivity`, so the change extends that path instead of adding a new entry point. Cold starts are covered too: the activity is kept as `unprocessedUserActivity` until the UI is ready.
- **Mirrors existing behaviour.** `showLocation(_:)` is modelled on the existing `showArticleURL(_:)`. Setting `currentSearch` already moves the map and runs the search.
- **Strict parsing.** `NSScanner` is used instead of `-doubleValue`, because `-doubleValue` turns `"abc"` into `0`, which is a valid coordinate in the Gulf of Guinea.

### Try it (simulator)

```bash
xcrun simctl openurl booted "wikipedia://places?lat=52.3547&lon=4.8339"
```

---

## Part 2 – Places app

### Features

- Fetches locations from [`locations.json`](https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json). The `name` field is optional: one entry has no name and is shown as "Unnamed location".
- Shows the locations in a list, with loading, error (with retry) and empty states.
- Tapping a location opens the modified Wikipedia app on that location.
- A **custom location** form (the "+" button):
  - validates latitude and longitude inline;
  - accepts both `52.35` and `52,35`, because many keyboard locales use a comma;
  - uses a keyboard that includes the minus sign.
- If Wikipedia can't be opened (for example, it isn't installed), an alert explains why. The result of `openURL` is used for this, so neither `canOpenURL` nor `LSApplicationQueriesSchemes` is needed.

### Architecture

```
Views (SwiftUI)          LocationsListView, LocationRow, CustomLocationView
   │
ViewModel (@MainActor)   LocationsViewModel  — state: idle / loading / loaded / failed
   │
Service (protocol)       LocationsProviding  ← RemoteLocationsService (URLSession)
   │
Models                   Location, LocationsResponse, CustomLocationInput, WikipediaDeepLink
```

- `LocationsProviding` is a protocol, so tests inject a mock and never touch the network.
- `WikipediaDeepLink` is the only place that knows the URL format shared with the Wikipedia app.
- `CustomLocationInput` keeps the input validation out of the view, so it can be unit-tested.
- The UI state is a single enum, so the view can't end up in an inconsistent state.

### Swift Concurrency

- The app and test targets build in **Swift 6 language mode** (complete concurrency checking). *Default Actor Isolation* is set to `nonisolated`, and only the view model is explicitly `@MainActor`.
- Networking uses `async`/`await` (`URLSession.data(from:)`) behind an `async throws` protocol.
- Model and service types are `Sendable`.
- Loading starts from `.task`, so it is tied to the view's lifetime and cancelled automatically. Cancellation (`CancellationError`, `URLError.cancelled`) resets the state to `idle` instead of showing an error.

### Accessibility

- **List rows:** each row is a single VoiceOver element. It has the location name as label, the coordinates as value and the hint "Opens this location in Wikipedia Places". The decorative chevron is hidden from VoiceOver.
- **Unnamed locations** are read as "Unnamed location", not as bare coordinates.
- **Form fields** have visible labels (`LabeledContent`) instead of placeholders, plus hints with the valid ranges.
- **Validation errors** are shown as text, not only as color.
- **Dynamic Type:** only system text styles are used, with no fixed font sizes.
- **Automated audit:** UI tests run `performAccessibilityAudit()` on the list and on the custom location form.
  - Contrast and Dynamic Type checks are currently excluded. The remaining findings come from system-drawn navigation bar buttons ("Cancel", "Open"): they don't scale with Dynamic Type, because iOS offers the Large Content Viewer instead, and their colors come from the bar material. Findings also come from the system `Form` footer style.
  - All other audit types (element description, hit region, traits, clipped text, …) are enforced.

### Adaptive layout (including iPhone Duo)

- The app doesn't set `UIRequiresFullScreen` and supports all orientations.
- The layout uses only `List`/`Form`/`NavigationStack`, without fixed sizes, so it adapts when the window changes size: rotation, iPad multitasking, or the outer and inner screen of a foldable device.
- The view model is kept in `@State`, so a size change doesn't reload the list.

---

## Build and run

**Requirements:** Xcode 26.5 or later. The Places deployment target is iOS 26.5. Use an iOS simulator for both apps.

### Wikipedia

```bash
scripts/setup_bundle_id   # answer "N" when asked to change the Team ID (not needed for the simulator)
open Wikipedia.xcodeproj
```

Select the **Wikipedia** scheme and a simulator, then run (⌘R).

`setup_bundle_id` generates `Configurations/OpenSourceDebug.xcconfig`, which is git-ignored but also required by the project.

> The Wikipedia target has a SwiftLint build phase (`swiftlint --fix`). Depending on the local SwiftLint version, it may rewrite some unrelated files in `WMFComponents/` and `Widgets/`. Those changes are not part of this assignment and were not committed.

### Places

```bash
open Places/Places.xcodeproj
```

Select the **Places** scheme and the **same simulator** used for Wikipedia, then run (⌘R).

### Tests

| Target | What it covers | How to run |
|---|---|---|
| `WikipediaUnitTests` → `NSUserActivity_WMFExtensions_wmf_activityForWikipediaScheme_Test` | Deep link parsing | Run that test class from the Wikipedia project |
| `PlacesTests` (Swift Testing) | JSON decoding (including the missing name), deep link URL building, range validation, custom input parsing (`.` and `,`, invalid values), view model success / failure / cancellation with a mock service | ⌘U in the Places project |
| `PlacesUITests` | Accessibility audit of the list and of the custom location form | ⌘U in the Places project. **Needs network access** (it loads the real JSON) |

---

## Assumptions and possible improvements

- **Scope of the Wikipedia tests.** Only deep link parsing is unit-tested on the Wikipedia side. The navigation to the Places tab and the map positioning were verified manually: warm start, cold start and invalid input.
- **Offline / caching.** The Places list is always fetched from the network. A local cache would let it work offline.
- **Localization.** All user-facing strings in Places are localizable (`Text`, `String(localized:)`), but no String Catalog with translations has been added yet.
- **Pull to refresh** on the list; for now a retry is only offered after an error.
- **Accessibility audit.** Narrow the exclusion from whole audit types to the specific system elements, and post VoiceOver announcements when a validation error appears.
