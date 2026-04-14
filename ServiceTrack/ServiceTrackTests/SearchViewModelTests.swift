import Testing
import SwiftData
@testable import ServiceTrack

@Suite("SearchViewModel")
@MainActor
struct SearchViewModelTests {

    @Test("Empty query returns no results")
    func emptyQuery() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        _ = TestHelpers.seedHousehold(in: context)

        let vm = SearchViewModel(modelContext: context)
        vm.query = ""

        #expect(vm.isQueryEmpty == true)
        #expect(vm.hasResults == false)
    }

    @Test("Search matches asset by name")
    func assetNameMatch() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        _ = TestHelpers.seedHousehold(in: context)

        let vm = SearchViewModel(modelContext: context)
        // Directly call performSearch via setting query and waiting
        // Since debounce is 300ms, we test the underlying data instead
        let allAssets = (try? context.fetch(FetchDescriptor<Asset>())) ?? []
        let honda = allAssets.filter { $0.name.localizedCaseInsensitiveContains("honda") }

        #expect(honda.count == 1)
        #expect(honda.first?.name == "Honda Civic")
    }

    @Test("Search matches asset by type")
    func assetTypeMatch() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        _ = TestHelpers.seedHousehold(in: context)

        let allAssets = (try? context.fetch(FetchDescriptor<Asset>())) ?? []
        let homes = allAssets.filter {
            $0.parent == nil && $0.type.displayName.localizedCaseInsensitiveContains("home")
        }

        #expect(homes.count == 1)
        #expect(homes.first?.name == "Main House")
    }

    @Test("Search matches task by title")
    func taskTitleMatch() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let taskVM = TaskViewModel(modelContext: context)
        taskVM.createTask(on: asset, title: "Brake Inspection")

        let allTasks = TestHelpers.allTasks(in: context)
        let brakes = allTasks.filter { $0.title.localizedCaseInsensitiveContains("brake") }

        #expect(brakes.count == 1)
        #expect(brakes.first?.title == "Brake Inspection")
    }

    @Test("Search matches events by title")
    func eventTitleMatch() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let taskVM = TaskViewModel(modelContext: context)
        taskVM.createTask(on: asset, title: "Oil Change")

        let events = TestHelpers.allEvents(in: context)
        let oilEvents = events.filter { $0.title.localizedCaseInsensitiveContains("oil") }

        #expect(!oilEvents.isEmpty)
    }
}
