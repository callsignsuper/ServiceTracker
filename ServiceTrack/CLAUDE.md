# ServiceTrack — Development Guide

## Quick Start

```bash
cd ServiceTrack
xcodegen generate        # Regenerate .xcodeproj from project.yml
open ServiceTrack.xcodeproj
```

## Tech Stack

- **Swift 6** / **SwiftUI** / **iOS 17.0+**
- **SwiftData** (7 models) with **CloudKit** automatic sync
- **No third-party dependencies** — Apple frameworks only
- Build config managed via **xcodegen** (`project.yml`)

## Architecture

- **MVVM** with `@Observable` ViewModels
- All ViewModels and Services are `@MainActor`
- `ModelContext` injected via constructor on ViewModels
- Services use `static let shared` singleton pattern (e.g., `HapticService`)
- Concurrency: `SWIFT_STRICT_CONCURRENCY: minimal`, async/await throughout

## Data Models

All SwiftData `@Model` classes live in `ServiceTrack/Models/`:
- `Household` → `HouseholdMember` (one-to-many)
- `Household` → `Asset` (one-to-many, recursive: `Asset.parent` / `Asset.children`)
- `Asset` → `ServiceTask`, `ServiceRecord`, `Document` (one-to-many)
- `HouseholdEvent` — unified feed model for all activity types

## Naming Conventions

- Views: `FooView` (in `Views/` subdirectories by feature)
- ViewModels: `FooViewModel` (in `ViewModels/`)
- Services: `FooService` (in `Services/`)
- Models: plain names (`Asset`, `ServiceTask`)
- Components: reusable UI in `Views/Components/`

## Key Patterns

- **Haptics**: All feedback goes through `HapticService` static methods — never call `UIImpactFeedbackGenerator` directly
- **Accessibility**: Every view needs VoiceOver labels, Dynamic Type support, Reduce Motion branches
- **Previews**: Use `PreviewData.container` for `#Preview` blocks
- **Widget refresh**: Call `WidgetCenter.shared.reloadAllTimelines()` after any `modelContext.save()` that changes tasks

## Testing

- **Swift Testing** framework (`@Test`, `#expect`, `@Suite`) — not XCTest
- Tests in `ServiceTrackTests/` target
- Use in-memory `ModelContainer` for test isolation (see `TestHelpers.swift`)

## Build Commands

```bash
# Build
xcodebuild -project ServiceTrack.xcodeproj -scheme ServiceTrack \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.4' \
  -configuration Debug build

# Test
xcodebuild -project ServiceTrack.xcodeproj -scheme ServiceTrack \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.4' \
  test

# Debug with seed data
# Launch args: -UITestSeedDemo YES -onboarding.completed YES
```

## Design System

- Asset colors: Car=blue, Motorcycle=orange, Boat=teal, Home=green
- Health: green=#34C759, yellow=#FF9500, red=#FF3B30
- Animations: `.spring(response: 0.5, dampingFraction: 0.8)` — respect Reduce Motion
- System fonts only, Dynamic Type everywhere
