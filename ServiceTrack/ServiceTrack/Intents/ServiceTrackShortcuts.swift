import AppIntents

struct ServiceTrackShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogServiceIntent(),
            phrases: [
                "Log service in \(.applicationName)",
                "Record maintenance in \(.applicationName)",
                "Log maintenance in \(.applicationName)"
            ],
            shortTitle: "Log Service",
            systemImageName: "wrench.and.screwdriver"
        )
    }
}
