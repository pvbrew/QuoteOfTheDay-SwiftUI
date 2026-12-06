# QuoteOfTheDay-SwiftUI

A SwiftUI iOS app that fetches a random quote and lets you save your favourites.

![CI](https://github.com/pvbrew/QuoteOfTheDay-SwiftUI/actions/workflows/ci.yml/badge.svg)

## Features

- Fetch a random quote from a remote API
- Mark quotes as favourites and browse them in a dedicated list
- Loading and error states with retry
- Accessibility support

## Architecture

Built with [The Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture) (TCA). State changes only through actions handled by reducers, and side effects go through injectable dependencies.

- **Features** (`Features/`)
  - `QuoteFeature` loads a random quote, toggles its favourite state and presents the favourites list.
  - `FavouritesFeature` loads and deletes saved favourites.
- **Views** (`Views/`) are SwiftUI views driven by a `StoreOf<Feature>`, with no business logic of their own.
- **Dependencies** (`Dependencies/`) are TCA clients injected into the reducers:
  - `QuoteClient` fetches a random quote through `APIClient`.
  - `FavouritesClient` reads and writes favourites in SwiftData.
  - Each client has `liveValue`, `previewValue` and `testValue`. The default `testValue` is "unimplemented", so a test fails if it calls a dependency it didn't override.
- **Networking** (`APIClient/`, `Adapters/`, `Builders/`, `URLSession/`) is built on protocols (`APIClient`, `SessionAdapter`, `URLBuilder`), so every piece can be mocked.
- **Storage** (`Storage/`) holds the SwiftData `FavouriteQuote` model and the shared `ModelContainer`. `FavouritesClient` is the only code that reads it, through the `modelContainer` dependency.

```
View ──action──▶ Reducer ──effect──▶ Client (Quote / Favourites)
  ▲                 │
  └───── state ◀────┘
```

## Getting started

```bash
git clone https://github.com/pvbrew/QuoteOfTheDay-SwiftUI.git
cd QuoteOfTheDay-SwiftUI
open QuoteOfTheDay-SwiftUI.xcodeproj
```

Select the `QuoteOfTheDay-SwiftUI` scheme and run on a simulator. Xcode resolves the Swift Package dependencies on first open. When it asks, choose **Trust & Enable** for the TCA macros.

## Tests

- **Features:** Swift Testing with TCA's `TestStore`. Every state change and effect is asserted, with clients overridden through `withDependencies`.
- **Clients:** `FavouritesClient` runs against an in-memory SwiftData container. `QuoteClient` runs against a stubbed `APIClientProtocol`.
- **Networking:** XCTest with protocol-based mocks.

Run them with `Cmd+U` in Xcode, or:

```bash
xcodebuild test -scheme QuoteOfTheDay-SwiftUI -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.2' -skipMacroValidation -skipPackagePluginValidation
```

The two skip flags let `xcodebuild` run the package macros and plugins without the interactive trust prompt. CI uses them too.

## License

Released under the [MIT License](LICENSE).
