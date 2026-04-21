//
//  GozPayApp.swift
//  GozPay
//
//  Created by Ermi Legg on 3/28/26.
//

import SwiftUI

@main
struct GozPayApp: App {
    @State private var appStateManager = AppStateManager()
    @State private var localizationManager = LocalizationManager.shared
    
    #if os(iOS)
    @UIApplicationDelegateAdaptor(GozPayAppDelegate.self) var appDelegate
    #endif

    private var isRunningInPreviews: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appStateManager)
                .environment(localizationManager)
                .environment(\.locale, localizationManager.locale)
                .preferredColorScheme(.light)
                .task {
                    guard !isRunningInPreviews else { return }
                    // Request push notification permission on launch
                    #if canImport(UserNotifications)
                    _ = await NotificationService.shared.requestPermission()
                    #endif
                }
        }
    }
}
