import Foundation
import Testing
import SwiftData
@testable import ServiceTrack

@Suite("Asset Hierarchy")
@MainActor
struct AssetHierarchyTests {

    @Test("Parent-child relationship works")
    func parentChild() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)

        let home = household.assets.first(where: { $0.type == .home })!
        let hvac = Asset(name: "HVAC System", type: .home)
        hvac.parent = home
        hvac.household = household
        context.insert(hvac)
        try? context.save()

        #expect(home.children.count == 1)
        #expect(home.children.first?.name == "HVAC System")
        #expect(hvac.parent?.id == home.id)
    }

    @Test("Open tasks filters correctly")
    func openTasks() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let taskVM = TaskViewModel(modelContext: context)
        taskVM.createTask(on: asset, title: "Task A")
        let taskB = taskVM.createTask(on: asset, title: "Task B")
        taskVM.complete(taskB, by: nil)

        #expect(asset.openTasks.count == 1)
        #expect(asset.openTasks.first?.title == "Task A")
    }

    @Test("Health status green when no tasks")
    func healthGreen() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        #expect(asset.healthStatus == .green)
    }

    @Test("Health status red when overdue tasks exist")
    func healthRed() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let task = ServiceTask(title: "Overdue Thing", eta: .today)
        task.createdAt = Calendar.current.date(byAdding: .day, value: -5, to: Date())!
        task.asset = asset
        context.insert(task)
        try? context.save()

        #expect(asset.healthStatus == .red)
    }

    @Test("Health status yellow with due-soon tasks")
    func healthYellow() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        // ETA today but just created — not overdue yet, but due soon
        let taskVM = TaskViewModel(modelContext: context)
        taskVM.createTask(on: asset, title: "Due Soon", eta: .today)

        #expect(asset.healthStatus == .yellow)
    }

    @Test("Overdue detection respects snoozed status")
    func snoozedNotOverdue() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let task = ServiceTask(title: "Snoozed Task", eta: .today)
        task.createdAt = Calendar.current.date(byAdding: .day, value: -5, to: Date())!
        task.status = .snoozed
        task.snoozedUntil = Calendar.current.date(byAdding: .day, value: 5, to: Date())
        task.asset = asset
        context.insert(task)
        try? context.save()

        #expect(task.isOverdue == false)
    }

    @Test("Completed tasks are not overdue")
    func completedNotOverdue() throws {
        let container = TestHelpers.makeContainer()
        let context = container.mainContext
        let household = TestHelpers.seedHousehold(in: context)
        let asset = household.assets.first!

        let task = ServiceTask(title: "Done Task", eta: .today)
        task.createdAt = Calendar.current.date(byAdding: .day, value: -5, to: Date())!
        task.status = .completed
        task.asset = asset
        context.insert(task)
        try? context.save()

        #expect(task.isOverdue == false)
    }
}
