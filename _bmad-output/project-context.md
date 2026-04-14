# Project Context — ServiceTrack

## Tech Stack
- Language: Swift 6
- UI Framework: SwiftUI
- Minimum iOS: 17.0
- Data Persistence: SwiftData
- Cloud Sync: CloudKit (private database for user data, shared zone for family)
- Notifications: UserNotifications framework
- Scanning: VisionKit (DataScannerViewController)
- PDF Generation: UIGraphicsPDFRenderer
- Charts: Swift Charts framework

## Code Conventions
- MVVM architecture
- Protocol-oriented design for services
- async/await for all asynchronous code (no Combine unless necessary)
- @Observable macro for view models (iOS 17+)
- #Preview macros for SwiftUI previews
- No third-party dependencies unless absolutely necessary

## Naming
- App name: ServiceTrack
- Bundle ID: com.yourcompany.servicetrack
- Views: suffixed with "View" (e.g., AssetDetailView)
- View Models: suffixed with "ViewModel"
- Models: plain names (Asset, ServiceRecord, Reminder)

## File Structure
```
ServiceTrack/
├── App/                  # App entry point, tab bar
├── Models/               # SwiftData models
├── ViewModels/           # @Observable view models
├── Views/
│   ├── Dashboard/
│   ├── Assets/
│   ├── Services/
│   ├── Reminders/
│   ├── Reports/
│   └── Settings/
├── Services/             # CloudKit, notifications, scanning
├── Utilities/            # Extensions, helpers
└── Resources/            # Assets, localization
```

## Testing
- XCTest for unit tests
- Swift Testing framework for new tests
- UI tests for critical flows (add asset, log service, set reminder)

## Design
- SF Symbols for all icons
- System colors with dark mode support
- Asset type colors: Car=Blue, Motorcycle=Orange, Boat=Teal, Home=Green
- Health status: Green=#34C759, Yellow=#FF9500, Red=#FF3B30
