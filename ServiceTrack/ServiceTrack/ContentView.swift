import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("onboarding.completed") private var onboardingCompleted: Bool = false
    @State private var onboardingDone: Bool = false

    private var debugForcedView: String? {
        ProcessInfo.processInfo.environment["UITestView"]
    }

    var body: some View {
        Group {
            if let forced = debugForcedView {
                debugView(for: forced)
            } else if onboardingCompleted || onboardingDone {
                mainTabs
            } else {
                OnboardingView(isCompleted: $onboardingDone)
                    .onChange(of: onboardingDone) { _, newValue in
                        if newValue {
                            onboardingCompleted = true
                        }
                    }
            }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.4), value: onboardingCompleted)
    }

    @ViewBuilder
    private func debugView(for name: String) -> some View {
        switch name {
        case "assets":
            AssetListView()
        case "feed":
            FeedView()
        case "settings":
            SettingsView()
        case "addAsset":
            AddAssetView()
        case "addTask":
            NavigationStack { CreateTaskView() }
        case "assetDetail":
            DebugFirstAssetDetail()
        case "taskDetail":
            DebugFirstTaskDetail()
        case "taskComplete":
            DebugFirstTaskComplete()
        case "onboarding":
            OnboardingView(isCompleted: .constant(false))
        default:
            mainTabs
        }
    }

    @ViewBuilder
    private var mainTabs: some View {
        TabView {
            FeedView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            AssetListView()
                .tabItem {
                    Label("Assets", systemImage: "square.grid.2x2.fill")
                }

            RunwayView()
                .tabItem {
                    Label("Runway", systemImage: "chart.bar.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}

// MARK: - UI-audit helpers (non-production)

/// Resolves the first non-sub Asset via @Query and shows its detail view.
private struct DebugFirstAssetDetail: View {
    @Query(sort: \Asset.createdAt) private var assets: [Asset]
    var body: some View {
        NavigationStack {
            if let asset = assets.first(where: { $0.parent == nil }) {
                AssetDetailView(asset: asset)
            } else {
                Text("No asset available")
            }
        }
    }
}

private struct DebugFirstTaskDetail: View {
    @Query private var tasks: [ServiceTask]
    var body: some View {
        NavigationStack {
            if let task = tasks.first {
                TaskDetailView(task: task)
            } else {
                Text("No task available")
            }
        }
    }
}

private struct DebugFirstTaskComplete: View {
    @Query private var tasks: [ServiceTask]
    var body: some View {
        if let task = tasks.first {
            TaskCompletionView(task: task)
        } else {
            Text("No task available")
        }
    }
}
