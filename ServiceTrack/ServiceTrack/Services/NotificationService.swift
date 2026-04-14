import Foundation
import UserNotifications

/// Local notification scheduling for ServiceTrack.
///
/// Policy (per spec):
/// - Maximum 1 push per hour (this service owns the scheduling, not throttling at runtime)
/// - No marketing / re-engagement / streak-pressure pushes
/// - All notifications are local; no remote push backend
@MainActor
final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    // MARK: - Category identifiers

    enum Category: String {
        case dailySummary = "DAILY_SUMMARY"
        case taskAssigned = "TASK_ASSIGNED"
        case taskOverdue = "TASK_OVERDUE"
        case taskCompleted = "TASK_COMPLETED"
    }

    enum Action: String {
        case done = "ACTION_DONE"
        case snooze1d = "ACTION_SNOOZE_1D"
        case reassign = "ACTION_REASSIGN"
        case viewAll = "ACTION_VIEW_ALL"
        case reactApplause = "ACTION_REACT_APPLAUSE"
    }

    // MARK: - Authorization

    func requestAuthorization() async -> Bool {
        do {
            let center = UNUserNotificationCenter.current()
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            await registerCategories()
            return granted
        } catch {
            return false
        }
    }

    func registerCategories() async {
        let center = UNUserNotificationCenter.current()

        let doneAction = UNNotificationAction(
            identifier: Action.done.rawValue,
            title: "Done ✓",
            options: [.foreground]
        )
        let snoozeAction = UNNotificationAction(
            identifier: Action.snooze1d.rawValue,
            title: "Snooze 1 day",
            options: []
        )
        let reassignAction = UNNotificationAction(
            identifier: Action.reassign.rawValue,
            title: "Reassign",
            options: [.foreground]
        )
        let viewAllAction = UNNotificationAction(
            identifier: Action.viewAll.rawValue,
            title: "View All",
            options: [.foreground]
        )
        let reactAction = UNNotificationAction(
            identifier: Action.reactApplause.rawValue,
            title: "👏",
            options: []
        )

        let dailySummary = UNNotificationCategory(
            identifier: Category.dailySummary.rawValue,
            actions: [viewAllAction],
            intentIdentifiers: [],
            options: []
        )
        let taskAssigned = UNNotificationCategory(
            identifier: Category.taskAssigned.rawValue,
            actions: [doneAction, snoozeAction, reassignAction],
            intentIdentifiers: [],
            options: []
        )
        let taskOverdue = UNNotificationCategory(
            identifier: Category.taskOverdue.rawValue,
            actions: [doneAction, snoozeAction],
            intentIdentifiers: [],
            options: []
        )
        let taskCompleted = UNNotificationCategory(
            identifier: Category.taskCompleted.rawValue,
            actions: [reactAction],
            intentIdentifiers: [],
            options: []
        )

        center.setNotificationCategories([dailySummary, taskAssigned, taskOverdue, taskCompleted])
    }

    // MARK: - Scheduling

    /// Schedule the daily morning summary at 8am local time.
    func scheduleDailySummary(title: String, body: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.categoryIdentifier = Category.dailySummary.rawValue
        content.sound = .default

        var date = DateComponents()
        date.hour = 8
        date.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: date, repeats: true)
        let req = UNNotificationRequest(identifier: "daily-summary", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(req)
    }

    /// Immediately deliver a task-assigned notification.
    func notifyTaskAssigned(from sender: String, taskTitle: String, assetName: String, taskId: UUID) async {
        let content = UNMutableNotificationContent()
        content.title = "\(sender) sent you a task 🏠"
        content.body = "\(taskTitle) — \(assetName)"
        content.categoryIdentifier = Category.taskAssigned.rawValue
        content.userInfo = ["taskId": taskId.uuidString]
        content.sound = .default

        let req = UNNotificationRequest(identifier: "task-assigned-\(taskId.uuidString)", content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(req)
    }

    /// Deliver a task-completed notification to the task's creator.
    func notifyTaskCompleted(completer: String, taskTitle: String, assetName: String, taskId: UUID) async {
        let content = UNMutableNotificationContent()
        content.title = "\(completer) completed \(taskTitle) ❤️"
        content.body = assetName
        content.categoryIdentifier = Category.taskCompleted.rawValue
        content.userInfo = ["taskId": taskId.uuidString]
        content.sound = .default

        let req = UNNotificationRequest(identifier: "task-completed-\(taskId.uuidString)", content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(req)
    }

    /// Schedule an overdue notification for the morning after the task's ETA passes.
    func scheduleOverdueReminder(taskId: UUID, taskTitle: String, assetName: String, fireAt: Date) async {
        let content = UNMutableNotificationContent()
        content.title = "Overdue: \(taskTitle)"
        content.body = "\(assetName) — was due"
        content.categoryIdentifier = Category.taskOverdue.rawValue
        content.userInfo = ["taskId": taskId.uuidString]
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireAt)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let req = UNNotificationRequest(identifier: "task-overdue-\(taskId.uuidString)", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(req)
    }

    /// Cancel a previously scheduled overdue reminder.
    func cancelOverdueReminder(taskId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["task-overdue-\(taskId.uuidString)"]
        )
    }
}
