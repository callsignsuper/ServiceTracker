import SwiftUI
import SwiftData

@main
struct ServiceTrackApp: App {
    var sharedModelContainer: ModelContainer = {
        // UI-audit mode: use an in-memory store seeded with PreviewData so
        // screenshots don't depend on manually stepping through onboarding.
        // Enabled via launch argument: -UITestSeedDemo YES
        let seedDemo = ProcessInfo.processInfo.arguments.contains("-UITestSeedDemo")
                    || ProcessInfo.processInfo.environment["UITestSeedDemo"] == "1"

        if seedDemo {
            return PreviewData.container
        }

        return SharedModelContainer.create()
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
