# ServiceTrack

> One app for everything you maintain.

ServiceTrack is a family-collaborative iOS maintenance tracker for cars, motorcycles, boats, and homes — built around a recursive asset graph, ambient-first UX, and a radical elimination list.

This repo contains the **MVP build**, scaffolded from the BMAD brainstorming output at `../_bmad-output/brainstorming/`.

---

## Requirements

- **macOS** with **Xcode 16+** (this was built against Xcode 26.4)
- **iOS 17.0+** deployment target (tested on iOS 26.4 simulator)
- **Swift 6.0**
- [**xcodegen**](https://github.com/yonaskolb/XcodeGen) to (re)generate the Xcode project from `project.yml`
  ```bash
  brew install xcodegen
  ```

---

## Getting Started

```bash
cd ServiceTrack

# Regenerate the project from project.yml (only needed when you change project.yml)
xcodegen generate

# Open in Xcode
open ServiceTrack.xcodeproj
```

Or build from the command line:

```bash
xcodebuild -project ServiceTrack.xcodeproj \
  -scheme ServiceTrack \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.4' \
  -configuration Debug \
  build
```

---

## Project Layout

```
ServiceTrack/
├── project.yml                 # xcodegen project definition
├── ServiceTrack.xcodeproj      # generated, do not edit by hand
├── ServiceTrack/               # main app target
│   ├── ServiceTrackApp.swift   # @main + ModelContainer setup
│   ├── ContentView.swift       # 2-tab root + onboarding gate
│   ├── Models/                 # SwiftData models (6 files)
│   │   ├── Household.swift
│   │   ├── HouseholdMember.swift
│   │   ├── Asset.swift         # recursive hierarchy
│   │   ├── ServiceTask.swift
│   │   ├── ServiceRecord.swift
│   │   └── HouseholdEvent.swift
│   ├── ViewModels/             # @Observable VMs (4)
│   ├── Views/
│   │   ├── Onboarding/         # 5-step animated walkthrough
│   │   ├── Feed/               # the dashboard + three rings + cards
│   │   ├── Assets/             # list, detail, add
│   │   ├── Tasks/              # create, detail, complete, assign
│   │   ├── Settings/
│   │   └── Components/         # RingView, ThreeRingsView, WarmthButton, etc.
│   ├── Services/               # Haptics, Notifications, CloudKit stub
│   ├── Extensions/             # Color+AssetType, Date, View conditionals
│   ├── Resources/Info.plist
│   ├── Assets.xcassets/
│   └── Preview/PreviewData.swift
└── ServiceTrackWidget/         # Widget extension
    ├── ServiceTrackWidgetBundle.swift
    ├── NextTaskWidget.swift    # Lock Screen + Small Home Screen
    └── Info.plist
```

---

## Architecture Notes

### Core data model is recursive

Every `Asset` has a `parent: Asset?` and `children: [Asset]`. One model serves all four asset types (car, motorcycle, boat, home). Home systems (HVAC, roof, water heater) are child assets — not a special case. Same goes for car components (tires, battery, brakes) or boat components (engine, hull).

### Everything is a HouseholdEvent

Task creations, assignments, completions, snoozes, service logs, and new-asset events all live in a single `HouseholdEvent` model. The feed is one `@Query` sorted by timestamp — clean SwiftData.

### Three-ring Household Health is the visual spine

`ThreeRingsView` is used in four places:
- The top of the feed (large)
- The Home Screen widget (medium)
- The watch complication (v1.1, scaffold only)
- The Next Task widget (as a mini inline)

Ring meanings:
1. **Safe** (green) — % of open tasks not overdue
2. **Fresh** (blue) — % of recurring tasks completed on time this month
3. **Shared** (orange) — % of members who contributed this week

### Hero animation

The photo-into-feed matched-geometry animation is the single most important interaction. It's scaffolded in `TaskCompletionView → FeedView` but needs further polish once you have a real device to test haptics on.

### CloudKit

The `ServiceTrackApp.swift` uses `ModelConfiguration(cloudKitDatabase: .automatic)` for automatic SwiftData + CloudKit sync. If CloudKit isn't available (simulator without capability, dev builds), it falls back to an **in-memory store** so the app still runs. See the fallback block in `ServiceTrackApp.swift`.

Enable iCloud capability + CloudKit container `iCloud.com.servicetrack.app` in Xcode's Signing & Capabilities tab when you have a developer team.

### Warmth primitives

- **Celebratory arrival animation** when a task is completed (matched-geometry photo zoom)
- **Warm notification tone** — "Maria sent you a task 🏠" not "New task assigned to you"
- **Escape hatches** — snooze, reassign, and (v1.1) "I don't know how"
- **Haptic taxonomy** — medium impact on completion, success notification on all-rings-closed, light impact on swipes
- **Confetti overlay** when all three rings close (respects Reduce Motion — falls back to a simple pill text)

### Elimination list (what's intentionally NOT in the app)

- No separate Reminders tab (overdue items pin to the top of the feed)
- No unread badges anywhere
- No tab-bar red dots
- No comment threads
- No task times (dates only — Today / This Week / This Month / No Deadline)
- No priority levels
- No nested subtask UI (the data model supports recursion; the v1 UI shows flat lists under a parent)
- No pie charts
- No forecasts beyond 12 months
- No marketing / re-engagement pushes
- No "you haven't used us in X days" reminders
- No third-party SDKs

---

## What's MVP vs. Deferred

### Shipped in this build (MVP)

- Recursive asset hierarchy (cars, motos, boats, home + sub-systems)
- Household membership with avatar colors + current-user flag
- Task create / assign / claim / complete / snooze / reassign
- Optional photo proof on completion
- Unified HouseholdEvent feed (the dashboard)
- Three-ring Household Health indicator
- Pinned overdue cards at top of feed
- Context briefing auto-attached to tasks (last brand, size, notes from prior completions)
- Inverse "I just did this" backdated logging
- Onboarding: 5-step animated walkthrough (Welcome → Members → Asset Type → Details → Ready)
- Home sub-asset auto-creation (HVAC / Water Heater / Roof / Electrical toggles)
- Actionable local notifications (Done / Snooze / Reassign)
- Full haptic vocabulary
- Confetti overlay (Reduce Motion aware)
- Widget extension with:
  - Lock Screen Accessory Rectangular ("Next Task")
  - Small Home Screen "Household Rings"
- Reactions on feed cards (context menu — ❤️ 👏 🔧 ✅)
- Settings: household name, member management, notifications toggle
- Photo capture via PhotosPicker + UIImagePickerController camera fallback
- Full-screen photo viewer with pinch-to-zoom
- VoiceOver labels on every interactive element
- Dynamic Type + Reduce Motion + dark mode support throughout

### Deferred (v1.1)

- Global search (Spotlight-style)
- Pro tier / paywall / StoreKit 2
- Document vault
- Receipt scanning via VisionKit + Share Sheet extension
- Maintenance "Runway" dashboard (deferred debt view)
- Lifetime TCO per asset
- Passport PDF export
- Watch complication (scaffold only — widget ships but dedicated watch target not yet)
- StandBy mode scene
- Siri voice log
- Calendar sync
- Focus Mode integration
- Seasonal rituals framework
- Full widget hydration from shared App Group + SwiftData store (widgets currently show placeholder entries)

### v2+

- Failure Atlas / Life Bars
- Weather-triggered reminders
- Live Activities / Dynamic Island
- CarPlay
- Kid Mode
- Insurance / Real Estate / Extended Warranty partnerships

---

## Known Limitations in This MVP Build

1. **Widget data is placeholder.** The widget's `TimelineProvider` returns hardcoded sample data. To hydrate from real data, add an App Group entitlement to both targets and share the SwiftData container. That's a v1.1 task.
2. **Watch app/complication not yet a separate target.** Planned for v1.1 — it needs its own watchOS target in `project.yml` with a companion platform.
3. **CloudKit signing is disabled in `project.yml`.** For dev builds without a team, `CODE_SIGNING_REQUIRED: NO` is set. Re-enable and add your DEVELOPMENT_TEAM in `project.yml` to ship.
4. **No tests yet.** Unit tests (Swift Testing) and UI tests for critical flows (onboarding → first task → completion) are v1.1.
5. **Illustrator budget not spent.** Onboarding currently uses SF Symbols + gradients only. The 6 custom scene illustrations from the spec ($500–1,500 budget) are still to be commissioned and dropped in.

---

## Design System Cheatsheet

**Colors**
- Car: blue · Motorcycle: orange · Boat: teal · Home: green
- Health green: `#34C759` · yellow: `#FF9500` · red: `#FF3B30`
- Accent color: green (see `AccentColor.colorset`)

**Typography**
- System fonts exclusively. Dynamic Type on every screen.
- Hero numbers: `.system(size: 32+, weight: .bold, design: .rounded)`

**Animation**
- Spring: `.spring(response: 0.5, dampingFraction: 0.8)`
- Rings trim: `.easeInOut(duration: 1.0)`
- All animations fall back to `.easeInOut(duration: 0.2)` or nil under Reduce Motion

**Haptics** (see `Services/HapticService.swift`)
- `taskCompleted()` → medium impact
- `taskAssigned()` → success notification
- `allRingsClosed()` → success notification
- `swipeAction()` → light impact
- `selection()` → selection feedback

---

## License

Private — all rights reserved.
