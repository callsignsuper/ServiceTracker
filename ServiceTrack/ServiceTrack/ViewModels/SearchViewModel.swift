import Foundation
import SwiftData
import Observation
import Combine

@Observable
@MainActor
final class SearchViewModel {
    private let modelContext: ModelContext

    var query: String = "" {
        didSet { scheduleSearch() }
    }

    private(set) var assetResults: [Asset] = []
    private(set) var taskResults: [ServiceTask] = []
    private(set) var eventResults: [HouseholdEvent] = []
    private(set) var isSearching: Bool = false

    var hasResults: Bool {
        !assetResults.isEmpty || !taskResults.isEmpty || !eventResults.isEmpty
    }

    var isQueryEmpty: Bool { query.trimmingCharacters(in: .whitespaces).isEmpty }

    private var searchTask: Task<Void, Never>?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    private func scheduleSearch() {
        searchTask?.cancel()
        let q = query
        searchTask = Task {
            // Debounce 300ms
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            performSearch(q)
        }
    }

    private func performSearch(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces).lowercased()
        guard !trimmed.isEmpty else {
            assetResults = []
            taskResults = []
            eventResults = []
            return
        }

        isSearching = true
        defer { isSearching = false }

        // Assets: search name, make, model
        let allAssets = (try? modelContext.fetch(FetchDescriptor<Asset>())) ?? []
        assetResults = allAssets.filter { asset in
            asset.parent == nil && (
                asset.name.localizedCaseInsensitiveContains(trimmed) ||
                (asset.make?.localizedCaseInsensitiveContains(trimmed) ?? false) ||
                (asset.model?.localizedCaseInsensitiveContains(trimmed) ?? false) ||
                asset.type.displayName.localizedCaseInsensitiveContains(trimmed)
            )
        }

        // Tasks: search title, description
        let allTasks = (try? modelContext.fetch(FetchDescriptor<ServiceTask>())) ?? []
        taskResults = allTasks.filter { task in
            task.title.localizedCaseInsensitiveContains(trimmed) ||
            (task.taskDescription?.localizedCaseInsensitiveContains(trimmed) ?? false) ||
            (task.asset?.name.localizedCaseInsensitiveContains(trimmed) ?? false)
        }

        // Events: search title, assetName, member name
        var eventDescriptor = FetchDescriptor<HouseholdEvent>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        eventDescriptor.fetchLimit = 200
        let allEvents = (try? modelContext.fetch(eventDescriptor)) ?? []
        eventResults = allEvents.filter { event in
            event.title.localizedCaseInsensitiveContains(trimmed) ||
            (event.assetName?.localizedCaseInsensitiveContains(trimmed) ?? false) ||
            (event.member?.name.localizedCaseInsensitiveContains(trimmed) ?? false)
        }
    }
}
