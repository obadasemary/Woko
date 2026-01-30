# Woko

An iOS application that displays a list of orders fetched from a remote API, built with UIKit and MVVM architecture.

## Overview

Woko is a clean, production-ready iOS app that demonstrates modern iOS development patterns including:
- MVVM architecture with Combine framework
- Type-safe networking with async/await support
- Programmatic UI development
- Offline-first capability with URL protocol stubbing
- Comprehensive unit test coverage

## Features

- Fetch and display orders from a remote API
- View order details including name, city, and price
- Offline mode with local mock data
- Spanish locale formatting for prices (EUR)
- Clean, programmatic UIKit interface
- Reactive data binding with Combine

## Architecture

### MVVM Pattern

The app follows the Model-View-ViewModel pattern:

- **Model**: Data models in [DTOs/](Woko/DTOs/) directory ([Order.swift](Woko/DTOs/Order.swift), [City.swift](Woko/DTOs/City.swift))
- **View**: UIKit views and view controllers in [UI/](Woko/UI/) directory
- **ViewModel**: Business logic and state management with Combine publishers

### Type-Safe Networking

The networking layer is built around the `Endpoint<A>` pattern for compile-time type safety:

```swift
// Define an endpoint
static func getOrders() -> Endpoint<[Order]> {
    return Endpoint(json: .get, url: URL(string: base + "b63af24a30ecf4fad015")!)
}

// Use with async/await
let orders = try await URLSession.shared.load(API.getOrders())

// Or with Combine
URLSession.shared.publisher(for: API.getOrders())
    .sink(receiveCompletion: { _ in }, receiveValue: { orders in })
```

Key components:
- [Endpoint.swift](Woko/Networking/Endpoint.swift): Generic endpoint definition
- [API.swift](Woko/Networking/API.swift): API endpoint factory methods
- [NetworkLoaderProtocol.swift](Woko/Networking/NetworkLoaderProtocol.swift): Protocol extended by URLSession

### Offline Support

The app includes full offline functionality using `URLProtocol` stubbing:
- [OfflineSupport.swift](Woko/Offline/OfflineSupport.swift): Custom URLProtocol for intercepting requests
- [MOCK_DATA.json](Woko/Offline/MOCK_DATA.json): Local mock data
- Automatic fallback when network is unavailable

## Requirements

- iOS 13.0+
- Xcode 15.0+
- Swift 5.9+

## Building the Project

```bash
# Build for debug
xcodebuild -project Woko.xcodeproj -scheme Woko -configuration Debug build

# Build for release
xcodebuild -project Woko.xcodeproj -scheme Woko -configuration Release build
```

## Running Tests

```bash
# Run all tests
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# Run only unit tests
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:WokoTests

# Run only UI tests
xcodebuild test -project Woko.xcodeproj -scheme Woko -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:WokoUITests
```

## Project Structure

```
Woko/
├── DTOs/                           # Data Transfer Objects
│   ├── Order.swift                 # Order model
│   └── City.swift                  # City enum
├── Networking/                     # Type-safe networking layer
│   ├── Endpoint.swift              # Generic endpoint definition
│   ├── API.swift                   # API endpoint factory
│   ├── NetworkLoaderProtocol.swift # URLSession protocol extension
│   ├── Errors.swift                # Network error types
│   └── URLSessionDataTaskProtocol.swift
├── Offline/                        # Offline/mock data support
│   ├── OfflineSupport.swift        # URLProtocol stubbing
│   └── MOCK_DATA.json              # Mock order data
├── UI/                             # View layer
│   └── OrderTableViewCell.swift/.xib
├── ViewController.swift            # Main view controller
├── SceneDelegate.swift             # App entry point
└── AppDelegate.swift
```

## Technologies Used

- **UIKit**: UI framework (programmatic layout, no storyboards)
- **Combine**: Reactive programming for data binding
- **Swift Concurrency**: async/await for networking
- **URLSession**: Native networking
- **XCTest**: Unit and UI testing
- **Auto Layout**: Programmatic constraint-based layout

## Code Conventions

- Programmatic UI only (no storyboards)
- Protocol-based design for testability
- Swift generics for type-safe APIs
- Spanish locale (es_ES) for currency formatting
- XIB files for custom table view cells

## License

Copyright © 2024. All rights reserved.
