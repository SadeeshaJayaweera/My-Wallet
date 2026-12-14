import Foundation
import UserNotifications

/// Schedules local notifications for budget threshold alerts and transaction review.
public struct BudgetNotificationScheduler: Sendable {
    public init() {}

    /// Requests notification authorization from the user.
    public func requestAuthorization() async -> Bool {
        await (try? UNUserNotificationCenter.current().requestAuthorization(options: [
            .alert,
            .sound
        ])) ?? false
    }

    /// Schedules an immediate local notification for a budget threshold alert.
    public func scheduleBudgetAlert(categoryName: String, percentUsed: Int) async throws {
        let content = UNMutableNotificationContent()
        content.title = "Budget Alert: \(categoryName)"
        content.body = "You have used \(percentUsed)% of your \(categoryName) budget."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "budget-\(categoryName)-\(percentUsed)",
            content: content,
            trigger: nil
        )
        try await UNUserNotificationCenter.current().add(request)
    }
}
