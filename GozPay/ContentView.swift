//
//  ContentView.swift
//  GozPay
//
//  Created by Ermi Legg on 3/28/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AppStateManager.self) private var appState
    @Environment(LocalizationManager.self) private var localizationManager
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        ZStack {
            switch appState.currentState {
            case .splash:
                SplashView {
                    appState.completeSplash()
                }
                .transition(.opacity)
                
            case .onboarding:
                OnboardingView {
                    appState.completeOnboarding()
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
                
            case .authentication:
                SignInView { user in
                    appState.signIn(user: user)
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
                
            case .main:
                MainTabView(user: appState.currentUser) {
                    appState.signOut()
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .opacity
                ))
            }
            
            // Lock screen overlay
            if appState.isLocked {
                AppLockView {
                    appState.unlock()
                }
                .transition(.opacity)
                .zIndex(100)
            }
            
            // PIN setup overlay (after first sign-in)
            if appState.needsPINSetup {
                AppLockView(onUnlock: {
                    appState.completePINSetup()
                    ToastManager.shared.success("PIN Created", message: "Your account is now secured")
                }, isSetup: true)
                .transition(.opacity)
                .zIndex(101)
            }
        }
        .id(localizationManager.currentLanguage.rawValue)
        .animation(.easeInOut(duration: 0.5), value: appState.currentState)
        .animation(.easeInOut(duration: 0.3), value: appState.isLocked)
        .animation(.easeInOut(duration: 0.3), value: appState.needsPINSetup)
        .gozToast()
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background:
                appState.lockApp()
            case .active:
                // Check if session timed out while in background
                appState.checkSessionTimeout()
                appState.recordActivity()
            default:
                break
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AppStateManager())
        .environment(LocalizationManager.shared)
        .environment(\.locale, LocalizationManager.shared.locale)
}
