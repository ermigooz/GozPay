//
//  NotificationService.swift
//  GozPay
//
//  Push notification registration and handling
//

import Foundation
import SwiftUI
#if canImport(UserNotifications)
import UserNotifications
#endif

// MARK: - Notification Types
enum GozNotificationType: String {
    case transferInitiated = "transfer_initiated"
    case transferProcessing = "transfer_processing"
    case transferCompleted = "transfer_completed"
    case transferFailed = "transfer_failed"
    case kycApproved = "kyc_approved"
    case kycRejected = "kyc_rejected"
    case rateAlert = "rate_alert"
    case promotion = "promotion"
    case security = "security"
    
    var icon: String {
        switch self {
        case .transferInitiated: return "paperplane.fill"
        case .transferProcessing: return "clock.fill"
        case .transferCompleted: return "checkmark.circle.fill"
        case .transferFailed: return "exclamationmark.circle.fill"
        case .kycApproved: return "checkmark.seal.fill"
        case .kycRejected: return "xmark.seal.fill"
        case .rateAlert: return "chart.line.uptrend.xyaxis"
        case .promotion: return "gift.fill"
        case .security: return "lock.shield.fill"
        }
    }
}

// MARK: - Notification Service
@Observable
class NotificationService {
    static let shared = NotificationService()
    
    var notifications: [NotificationItem] = []
    var unreadCount: Int = 0
    var isAuthorized = false
    var isLoading = false
    
    // Settings
    var transferUpdatesEnabled = true
    var promotionsEnabled = true
    var securityEnabled = true
    var rateAlertsEnabled = false
    
    private let client = APIClient.shared

    private var isRunningInPreviews: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }
    
    // MARK: - Request Permission
    #if canImport(UserNotifications)
    func requestPermission() async -> Bool {
        guard !isRunningInPreviews else { return false }
        let center = UNUserNotificationCenter.current()
        
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            isAuthorized = granted
            
            if granted {
                registerForRemoteNotifications()
            }
            
            return granted
        } catch {
            return false
        }
    }
    
    func checkPermissionStatus() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }
    
    @MainActor
    private func registerForRemoteNotifications() {
        guard !isRunningInPreviews else { return }
        #if os(iOS)
        UIApplication.shared.registerForRemoteNotifications()
        #endif
    }
    #endif
    
    // MARK: - Handle Device Token
    func handleDeviceToken(_ token: Data) async {
        let tokenString = token.map { String(format: "%02.2hhx", $0) }.joined()
        do {
            try await AuthService.shared.registerDevice(token: tokenString)
        } catch {
            // Retry later
        }
    }
    
    // MARK: - Handle Push Notification
    func handleNotification(userInfo: [AnyHashable: Any]) {
        // Parse notification data
        guard let typeString = userInfo["type"] as? String,
              let _ = GozNotificationType(rawValue: typeString) else {
            return
        }
        
        // Refresh notifications list
        Task { await fetchNotifications() }
        
        // Handle deep linking based on type
        if let referenceId = userInfo["reference_id"] as? String {
            handleDeepLink(type: typeString, referenceId: referenceId)
        }
    }
    
    private func handleDeepLink(type: String, referenceId: String) {
        // Post notification for the app to handle navigation
        NotificationCenter.default.post(
            name: .gozPayDeepLink,
            object: nil,
            userInfo: [
                "type": type,
                "referenceId": referenceId
            ]
        )
    }
    
    // MARK: - Fetch Notifications
    func fetchNotifications() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let response: APIResponse<[NotificationItem]> = try await client.request(
                endpoint: NotificationAPI.list
            )
            notifications = response.data ?? []
            unreadCount = notifications.filter { !$0.isRead }.count
        } catch {
            // Keep existing notifications on error
        }
    }
    
    // MARK: - Mark as Read
    func markAllAsRead() async {
        do {
            let _: APIResponse<EmptyResponse> = try await client.request(
                endpoint: NotificationAPI.markRead,
                method: .post
            )
            unreadCount = 0
        } catch {
            // Silent fail
        }
    }
    
    // MARK: - Update Settings
    func updateSettings() async {
        let request = NotificationSettingsRequest(
            transferUpdates: transferUpdatesEnabled,
            promotions: promotionsEnabled,
            security: securityEnabled,
            rateAlerts: rateAlertsEnabled
        )
        
        do {
            let _: APIResponse<EmptyResponse> = try await client.request(
                endpoint: NotificationAPI.settings,
                method: .put,
                body: request
            )
        } catch {
            // Silent fail
        }
    }
    
    // MARK: - Schedule Local Notification
    #if canImport(UserNotifications)
    func scheduleLocalNotification(title: String, body: String, delay: TimeInterval = 0) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(delay, 1),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    #endif
}

// MARK: - Notification Names
extension Notification.Name {
    static let gozPayDeepLink = Notification.Name("GozPayDeepLink")
    static let gozPayTransferUpdate = Notification.Name("GozPayTransferUpdate")
}
