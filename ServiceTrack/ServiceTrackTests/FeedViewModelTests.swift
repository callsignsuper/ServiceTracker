import Foundation
import Testing
import SwiftData
@testable import ServiceTrack

@Suite("FeedViewModel")
@MainActor
struct FeedViewModelTests {

    @Test("Empty household returns zero rings")
    func emptyRings() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext

        let vm = FeedViewModel(modelContext: context)
        let state = vm.computeRingState()

        #expect(state.safe == 0)
        #expect(state.fresh == 0)
        #expect(state.shared == 0)
    }

    @Test("All tasks current gives safe = 1.0")
    func safePerfect() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let taskVM = TaskViewModel(modelContext: context)
        // Create non-overdue tasks (no deadline = never overdue)
        taskVM.createTask(on: asset, title: "Check A", eta: .none)
        taskVM.createTask(on: asset, title: "Check B", eta: .none)

        let vm = FeedViewModel(modelContext: context)
        let state = vm.computeRingState()

        #expect(state.safe == 1.0)
    }

    @Test("Overdue tasks reduce safe ring")
    func safeWithOverdue() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        // Create a task that's overdue (today ETA, created in the past)
        let task = ServiceTask(title: "Overdue Task", eta: .today)
        task.createdAt = Calendar.current.date(byAdding: .day, value: -5, to: Date())!
        task.asset = asset
        context.insert(task)
        try? context.save()

        // Create a non-overdue task
        let taskVM = TaskViewModel(modelContext: context)
        taskVM.createTask(on: asset, title: "On Time", eta: .none)

        let vm = FeedViewModel(modelContext: context)
        let state = vm.computeRingState()

        // 1 overdue out of 2 open => safe = 0.5
        #expect(state.safe == 0.5)
    }

    @Test("No recurring tasks gives fresh = 1.0")
    func freshNoRecurring() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let taskVM = TaskViewModel(modelContext: context)
        taskVM.createTask(on: asset, title: "One-off", eta: .none)

        let vm = FeedViewModel(modelContext: context)
        let state = vm.computeRingState()
        #expect(state.fresh == 1.0)
    }

    @Test("allClosed true when all rings at 1.0")
    func allClosed() throws {
        let state = FeedViewModel.RingState(safe: 1.0, fresh: 1.0, shared: 1.0)
        #expect(state.allClosed == true)
    }

    @Test("allClosed false when any ring below 1.0")
    func notAllClosed() throws {
        let state = FeedViewModel.RingState(safe: 0.8, fresh: 1.0, shared: 1.0)
        #expect(state.allClosed == false)
    }

    @Test("Overdue count matches")
    func overdueCount() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let task = ServiceTask(title: "Late Task", eta: .today)
        task.createdAt = Calendar.current.date(byAdding: .day, value: -3, to: Date())!
        task.asset = asset
        context.insert(task)
        try? context.save()

        let vm = FeedViewModel(modelContext: context)
        #expect(vm.overdueCount() == 1)
    }
}
