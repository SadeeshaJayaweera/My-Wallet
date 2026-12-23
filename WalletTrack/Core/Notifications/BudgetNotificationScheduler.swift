import Foundation
import UserNotifications

/// Notification action identifiers for interactive transaction review and bill reminders.
public enum WalletNotificationAction {
    public static let confirmTransaction = "WALLETTRACK_CONFIRM_TX"
    public static let reviewTransaction = "WALLETTRACK_REVIEW_TX"
    public static let transactionCategory = "WALLETTRACK_TX_CATEGORY"
}

/// Schedules local notifications and registers interactive notification categories.
public final class BudgetNotificationScheduler: NSObject, @unchecked Sendable {
    public static let shared = BudgetNotificationScheduler()

    override public init() {
        super.init()
    }

    /// Registers notification categories and attaches the delegate at app launch.
    public func configure() {
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        let confirmAction = UNNotificationAction(
            identifier: WalletNotificationAction.confirmTransaction,
            title: "Confirm",
            options: []
        )
        let reviewAction = UNNotificationAction(
            identifier: WalletNotificationAction.reviewTransaction,
            title: "Edit",
            options: [.foreground]
        )
        let txCategory = UNNotificationCategory(
            identifier: WalletNotificationAction.transactionCategory,
            actions: [confirmAction, reviewAction],
            intentIdentifiers: []
        )
        center.setNotificationCategories([txCategory])
    }

    /// Requests notification authorization from the user.
    public func requestAuthorization() async -> Bool {
        await (try? UNUserNotificationCenter.current().requestAuthorization(options: [
            .alert,
            .sound,
            .badge
        ])) ?? false
    }

    /// Schedules an immediate local notification for a budget threshold alert
    /// when budget alerts are enabled in user settings.
    public func scheduleBudgetAlert(categoryName: String, percentUsed: Int) async throws {
        let isEnabled = UserDefaults.standard.object(
            forKey: "wallettrack.budgetAlertsEnabled"
        ) as? Bool ?? true
        guard isEnabled else { return }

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

    /// Schedules a reminder 1 day before a recurring bill is due.
    public func scheduleBillReminder(
        title: String,
        amountText: String,
        dueDate: Date
    ) async throws {
        let reminderDate = dueDate.addingTimeInterval(-86400)
        guard reminderDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Upcoming Bill: \(title)"
        content.body = "\(amountText) is due tomorrow."
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminderDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "bill-\(title)-\(Int(dueDate.timeIntervalSince1970))",
            content: content,
            trigger: trigger
        )
        try await UNUserNotificationCenter.current().add(request)
    }
}

extension BudgetNotificationScheduler: UNUserNotificationCenterDelegate {}
