import Testing
import SwiftData
@testable import ServiceTrack

@Suite("TaskViewModel")
@MainActor
struct TaskViewModelTests {

    @Test("Create task sets correct status when unassigned")
    func createTaskUnassigned() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let vm = TaskViewModel(modelContext: context)
        let task = vm.createTask(on: asset, title: "Oil Change", eta: .thisWeek)

        #expect(task.title == "Oil Change")
        #expect(task.status == .open)
        #expect(task.eta == .thisWeek)
        #expect(task.asset?.id == asset.id)
    }

    @Test("Create task sets claimed when assigned")
    func createTaskAssigned() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!
        let member = household.members.first!

        let vm = TaskViewModel(modelContext: context)
        let task = vm.createTask(on: asset, title: "Tire Rotation", assignee: member)

        #expect(task.status == .claimed)
        #expect(task.assignee?.id == member.id)
    }

    @Test("Complete sets status and creates event")
    func completeTask() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!
        let member = household.members.first!

        let vm = TaskViewModel(modelContext: context)
        let task = vm.createTask(on: asset, title: "Brake Check", assignee: member)

        let event = vm.complete(task, by: member, notes: "All good", cost: 120)

        #expect(task.status == .completed)
        #expect(task.completedAt != nil)
        #expect(task.completedBy?.id == member.id)
        #expect(task.completionNotes == "All good")
        #expect(task.completionCost == 120)
        #expect(event.type == .taskCompleted)
    }

    @Test("Snooze sets snoozed status")
    func snoozeTask() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let vm = TaskViewModel(modelContext: context)
        let task = vm.createTask(on: asset, title: "Air Filter")
        vm.snooze(task, days: 3)

        #expect(task.status == .snoozed)
        #expect(task.snoozedUntil != nil)
    }

    @Test("Reassign changes assignee and status")
    func reassignTask() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!
        let alice = household.members.first(where: { $0.name == "Alice" })!
        let bob = household.members.first(where: { $0.name == "Bob" })!

        let vm = TaskViewModel(modelContext: context)
        let task = vm.createTask(on: asset, title: "Wiper Blades", assignee: alice)
        vm.reassign(task, to: bob)

        #expect(task.assignee?.id == bob.id)
        #expect(task.status == .claimed)
    }

    @Test("Complete creates ServiceRecord on asset")
    func completeCreatesRecord() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let vm = TaskViewModel(modelContext: context)
        let task = vm.createTask(on: asset, title: "Oil Change")
        vm.complete(task, by: nil, cost: 75)

        let records = asset.serviceRecords
        #expect(records.count == 1)
        #expect(records.first?.title == "Oil Change")
        #expect(records.first?.cost == 75)
    }

    @Test("Context briefing auto-attaches from prior completed task")
    func contextBriefing() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let vm = TaskViewModel(modelContext: context)

        // First task completed with brand info
        let first = vm.createTask(on: asset, title: "Oil Change")
        first.contextLastBrand = "Mobil 1"
        first.contextLastSize = "5W-30"
        vm.complete(first, by: nil, notes: "Used 5 quarts")

        // Second task with same title should get context
        let second = vm.createTask(on: asset, title: "Oil Change")
        #expect(second.contextLastBrand == "Mobil 1")
        #expect(second.contextLastSize == "5W-30")
    }
}
