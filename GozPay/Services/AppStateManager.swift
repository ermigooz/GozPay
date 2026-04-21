//
//  AppStateManager.swift
//  GozPay
//
//  Manages the overall app state and navigation flow
//

import SwiftUI

@Observable
class AppStateManager {
    var currentState: AppState = .splash
    var isOnboardingComplete: Bool
    var isAuthenticated: Bool
    var currentUser: GozUser?
    var isLocked: Bool = false
    var needsPINSetup: Bool = false
    
    // MARK: - User Country & Currency Preference
    
    /// The user's selected sending country code (ISO 2-letter, e.g. "US")
    var selectedCountryCode: String {
        didSet {
            UserDefaults.standard.set(selectedCountryCode, forKey: "selectedCountryCode")
        }
    }
    
    /// The resolved SendingCountry model for the current selection
    var selectedCountry: SendingCountry {
        SendingCountry.supportedCountries.first(where: { $0.code == selectedCountryCode })
            ?? SendingCountry.supportedCountries[0]
    }
    
    /// Convenience: the user's selected currency code (e.g. "USD")
    var selectedCurrencyCode: String { selectedCountry.currencyCode }
    
    /// Convenience: the user's selected currency symbol (e.g. "$")
    var selectedCurrencySymbol: String { selectedCountry.currencySymbol }
    
    private let keychain = KeychainService.shared
    
    /// Session timeout: auto-lock after this many seconds of inactivity
    private let sessionTimeoutInterval: TimeInterval = 5 * 60 // 5 minutes
    private var lastActivityDate: Date = Date()
    
    init() {
        self.isOnboardingComplete = UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        self.isAuthenticated = UserDefaults.standard.bool(forKey: "isAuthenticated")
        self.selectedCountryCode = UserDefaults.standard.string(forKey: "selectedCountryCode") ?? "US"
    }
    
    func completeSplash() {
        withAnimation(.easeInOut(duration: 0.5)) {
            if !isOnboardingComplete {
                currentState = .onboarding
            } else if !isAuthenticated {
                currentState = .authentication
            } else {
                // Restore demo user if session persisted but user object is nil
                if currentUser == nil && AuthService.shared.useDemoMode {
                    currentUser = Self.demoUser
                }
                // Show lock screen if PIN is set
                if keychain.hasPIN {
                    isLocked = true
                }
                currentState = .main
            }
        }
    }
    
    func completeOnboarding() {
        isOnboardingComplete = true
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        withAnimation(.easeInOut(duration: 0.5)) {
            currentState = .authentication
        }
    }
    
    func signIn(user: GozUser) {
        currentUser = user
        isAuthenticated = true
        UserDefaults.standard.set(true, forKey: "isAuthenticated")
        
        // Store auth token securely
        keychain.authToken = "demo_token_\(user.id)"
        
        withAnimation(.easeInOut(duration: 0.5)) {
            // Prompt PIN setup if user doesn't have one yet
            if !keychain.hasPIN {
                needsPINSetup = true
            }
            currentState = .main
        }
    }
    
    func completePINSetup() {
        withAnimation(.easeInOut(duration: 0.3)) {
            needsPINSetup = false
        }
    }
    
    func unlock() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isLocked = false
        }
    }
    
    func lockApp() {
        if keychain.hasPIN {
            withAnimation(.easeInOut(duration: 0.3)) {
                isLocked = true
            }
        }
    }
    
    /// Call this to record user activity (resets the timeout timer)
    func recordActivity() {
        lastActivityDate = Date()
    }
    
    /// Call when app returns to foreground to check if session expired
    func checkSessionTimeout() {
        guard keychain.hasPIN, !isLocked, currentState == .main else { return }
        let elapsed = Date().timeIntervalSince(lastActivityDate)
        if elapsed >= sessionTimeoutInterval {
            lockApp()
        }
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.set(false, forKey: "isAuthenticated")
        keychain.authToken = nil
        keychain.refreshToken = nil
        // Sign out from API
        Task { await AuthService.shared.signOut() }
        withAnimation(.easeInOut(duration: 0.5)) {
            currentState = .authentication
        }
    }
    
    // Demo user for development
    static var demoUser: GozUser {
        GozUser(
            id: "demo-001",
            firstName: "Abebe",
            lastName: "Kebede",
            email: "abebe@example.com",
            phone: "+12025551234",
            country: "US",
            profileImageURL: nil,
            kycStatus: .verified,
            isVerified: true,
            createdAt: Date()
        )
    }
}
