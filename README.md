# ListKit

Smart list manager for iOS — shopping, task, and goal lists with MVVM-C, Core Data, and Combine.

## Requirements

- Xcode 15+
- iOS 16.0+
- Swift 5.9+

## Localization

The app supports **English** (default) and **Portuguese (Brazil)**.

- String Catalog: [`ListKit/Resources/Localizable.xcstrings`](ListKit/Resources/Localizable.xcstrings) — edit translations in Xcode’s String Catalog editor
- Code access: [`L10n`](ListKit/Utilities/L10n.swift) helper wrapping `String(localized:)`

Change language in iOS **Settings → General → Language & Region** (or the simulator scheme language).

## Getting started

```bash
open ListKit.xcodeproj
```

Run the **ListKit** scheme on a simulator or device.

## Architecture

MVVM-C with UIKit screens, Combine bindings, Core Data persistence, and zero third-party dependencies.

## Tests

```bash
xcodebuild test -scheme ListKit -destination 'platform=iOS Simulator,name=iPhone 16'
```
