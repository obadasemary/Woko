# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Woko is an iOS application built with UIKit that displays a list of orders fetched from a remote API. The app uses a programmatic UI approach (no storyboards) and implements a custom type-safe networking layer.

## Build and Test Commands

### Building the Project
```bash
# Build the main app
xcodebuild -project Woko.xcodeproj -scheme Woko -configuration Debug build

# Build for release
xcodebuild -project Woko.xcodeproj -scheme Woko -configuration Release build
```

### Running Tests
```bash
# Run all tests
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# Run only unit tests
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:WokoTests

# Run only UI tests
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:WokoUITests

# Run a specific test
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:WokoTests/WokoTests/test_fetchOrder_OnSuccess
```

## Architecture

### Networking Layer

The project uses a custom, type-safe networking architecture built around the `Endpoint<A>` pattern:

- **Endpoint<A>**: Generic struct that represents an API endpoint returning values of type `A`. Contains URL, HTTP method, headers, and a parse function to convert responses into typed values.
- **NetworkLoaderProtocol**: Protocol defining the contract for loading endpoints. Extended by `URLSession` to provide both callback-based and async/await implementations.
- **API**: Enum containing static factory methods that create configured endpoints (e.g., `API.getOrders()` returns an `Endpoint<[Order]>`).

This architecture provides:
- Type-safe API definitions
- Automatic JSON decoding for `Codable` types
- Support for async/await, callbacks, and Combine publishers
- Testable design through protocol abstraction

Example endpoint creation:
```swift
// In API.swift
static func getOrders() -> Endpoint<[Order]> {
  return Endpoint(json: .get, url: URL(string: base + "b63af24a30ecf4fad015")!)
}

// Usage with async/await
let orders = try await URLSession.shared.load(API.getOrders())
```

### Offline Support

The app implements offline functionality using `URLProtocol` stubbing:

- **OfflineHTTPStubURLProtocol**: Custom `URLProtocol` subclass that intercepts network requests and returns mock data from local JSON files.
- **registerOfflineSupport()**: Function in [SceneDelegate.swift](Woko/SceneDelegate.swift:34) that registers URL-to-data mappings for offline mode.
- **MOCK_DATA.json**: Contains sample order data used when the app is in offline mode.

The offline support is registered at app startup before any network requests are made.

### UI Architecture

The app uses UIKit with programmatic layout (no storyboards):

- **SceneDelegate**: Entry point that sets up the window and navigation controller. Registers offline support on startup.
- **ViewController**: Main view controller displaying orders in a UITableView. Uses `setOrder(orders:)` to update the displayed data.
- **OrderTableViewCell**: Custom cell loaded from XIB file to display individual order information (name, price).
- All layout uses Auto Layout with `NSLayoutConstraint`.

### Data Models

- **Order**: Main DTO representing an order with id, name, favorite status, city, and price. Conforms to `Codable` and `Comparable`.
- **City**: Enum representing Spanish and Italian cities where orders can be placed.

The models use custom `CodingKeys` to map JSON keys to Swift property names (e.g., "favorite" → "isFavorite").

## Code Conventions

- **Programmatic UI**: All UI is created programmatically. Do not use or create storyboard files.
- **Protocol-based design**: Networking uses protocols for testability (`NetworkLoaderProtocol`, `URLSessionDataTaskProtocol`).
- **Generic types**: The networking layer heavily uses Swift generics for type safety.
- **Spanish locale**: Price formatting uses Spanish locale (`es_ES`) with Euro currency.
- **XIB files**: Custom table view cells use XIB files for layout (loaded with `UINib`).

## Project Structure

```
Woko/
├── DTOs/                    # Data Transfer Objects (models)
├── Networking/              # Type-safe networking layer
│   ├── Endpoint.swift       # Generic endpoint definition
│   ├── API.swift            # API endpoint factory
│   ├── NetworkLoaderProtocol.swift
│   ├── Errors.swift         # Network error types
│   └── URLSessionDataTaskProtocol.swift
├── Offline/                 # Offline/mock data support
│   ├── OfflineSupport.swift # URLProtocol stubbing
│   └── MOCK_DATA.json       # Mock order data
├── UI/                      # View layer (cells, custom views)
└── ViewController.swift     # Main view controller
```

## Key Files

- [SceneDelegate.swift](Woko/SceneDelegate.swift): App entry point, registers offline support
- [Endpoint.swift](Woko/Networking/Endpoint.swift): Core networking abstraction
- [API.swift](Woko/Networking/API.swift): API endpoint definitions
- [NetworkLoaderProtocol.swift](Woko/Networking/NetworkLoaderProtocol.swift): Protocol extended by URLSession
- [OfflineSupport.swift](Woko/Offline/OfflineSupport.swift): URLProtocol-based mocking system
- [Order.swift](Woko/DTOs/Order.swift): Main data model
