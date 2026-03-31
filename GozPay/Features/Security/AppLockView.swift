//
//  AppLockView.swift
//  GozPay
//
//  PIN entry + biometric unlock screen for app security
//

import SwiftUI

struct AppLockView: View {
    var onUnlock: () -> Void
    var isSetup: Bool = false
    
    @State private var enteredPIN = ""
    @State private var confirmPIN = ""
    @State private var isConfirming = false
    @State private var shake = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var attempts = 0
    
    private let pinLength = 6
    private let biometric = BiometricAuthService.shared
    private let keychain = KeychainService.shared
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Circle()
                .fill(GozColors.primaryPurple.opacity(0.1))
                .frame(width: 300, height: 300)
                .blur(radius: 100)
                .offset(x: -80, y: -250)
            
            Circle()
                .fill(GozColors.accentPurple.opacity(0.06))
                .frame(width: 200, height: 200)
                .blur(radius: 80)
                .offset(x: 60, y: 300)
            
            VStack(spacing: 32) {
                Spacer()
                
                // Lock icon
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 80, height: 80)
                        .shadow(color: GozColors.primaryPurple.opacity(0.15), radius: 20, y: 8)
                    
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [GozColors.primaryPurple, GozColors.accentPurple, GozColors.primaryPurple],
                                center: .center
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: isSetup ? "lock.badge.plus" : "lock.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [GozColors.primaryPurple, GozColors.accentPurple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                
                VStack(spacing: 8) {
                    Text(titleText)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    
                    Text(subtitleText)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                // PIN dots
                HStack(spacing: 16) {
                    ForEach(0..<pinLength, id: \.self) { index in
                        PINDot(isFilled: index < currentPIN.count)
                    }
                }
                .offset(x: shake ? 10 : 0)
                
                if showError {
                    Text(errorMessage)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.danger)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
                
                Spacer()
                
                // Number pad
                VStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 24) {
                            ForEach(1...3, id: \.self) { col in
                                let number = row * 3 + col
                                PINKeyButton(label: "\(number)") {
                                    appendDigit("\(number)")
                                }
                            }
                        }
                    }
                    
                    HStack(spacing: 24) {
                        if !isSetup && biometric.isEnabled {
                            PINKeyButton(label: "", systemImage: biometric.biometricType.iconName) {
                                authenticateWithBiometric()
                            }
                        } else {
                            Color.clear.frame(width: 72, height: 72)
                        }
                        
                        PINKeyButton(label: "0") {
                            appendDigit("0")
                        }
                        
                        PINKeyButton(label: "", systemImage: "delete.left.fill") {
                            deleteLastDigit()
                        }
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            if !isSetup && biometric.isEnabled {
                authenticateWithBiometric()
            }
        }
    }
    
    private var currentPIN: String {
        isConfirming ? confirmPIN : enteredPIN
    }
    
    private var titleText: String {
        if isSetup {
            return isConfirming ? "Confirm Your PIN" : "Create a PIN"
        }
        return "Welcome Back"
    }
    
    private var subtitleText: String {
        if isSetup {
            return isConfirming ? "Re-enter your 6-digit PIN" : "Create a 6-digit PIN to secure your account"
        }
        return "Enter your PIN to continue"
    }
    
    private func appendDigit(_ digit: String) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        
        withAnimation(.easeInOut(duration: 0.15)) {
            showError = false
        }
        
        if isConfirming {
            guard confirmPIN.count < pinLength else { return }
            confirmPIN += digit
            if confirmPIN.count == pinLength {
                validateConfirmation()
            }
        } else {
            guard enteredPIN.count < pinLength else { return }
            enteredPIN += digit
            if enteredPIN.count == pinLength {
                if isSetup {
                    withAnimation { isConfirming = true }
                } else {
                    validatePIN()
                }
            }
        }
    }
    
    private func deleteLastDigit() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        
        if isConfirming {
            if !confirmPIN.isEmpty { confirmPIN.removeLast() }
        } else {
            if !enteredPIN.isEmpty { enteredPIN.removeLast() }
        }
    }
    
    private func validatePIN() {
        if keychain.verifyPIN(enteredPIN) {
            #if canImport(UIKit)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            #endif
            onUnlock()
        } else {
            attempts += 1
            triggerError("Incorrect PIN. Try again.")
            enteredPIN = ""
        }
    }
    
    private func validateConfirmation() {
        if confirmPIN == enteredPIN {
            keychain.storedPIN = enteredPIN
            #if canImport(UIKit)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            #endif
            onUnlock()
        } else {
            triggerError("PINs don't match. Try again.")
            confirmPIN = ""
            enteredPIN = ""
            isConfirming = false
        }
    }
    
    private func triggerError(_ message: String) {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        #endif
        
        errorMessage = message
        withAnimation(.easeInOut(duration: 0.15)) {
            showError = true
        }
        withAnimation(.default.repeatCount(3, autoreverses: true).speed(6)) {
            shake = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            shake = false
        }
    }
    
    private func authenticateWithBiometric() {
        Task {
            let success = await biometric.authenticate()
            if success {
                await MainActor.run {
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    #endif
                    onUnlock()
                }
            }
        }
    }
}

// MARK: - PIN Dot
struct PINDot: View {
    let isFilled: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isFilled ? GozColors.primaryPurple : GozColors.border.opacity(0.5))
                .frame(width: 14, height: 14)
                .scaleEffect(isFilled ? 1.2 : 1.0)
                .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isFilled)
            
            if isFilled {
                Circle()
                    .fill(GozColors.primaryPurple)
                    .frame(width: 14, height: 14)
                    .shadow(color: GozColors.primaryPurple.opacity(0.4), radius: 4)
            }
        }
    }
}

// MARK: - PIN Key Button
struct PINKeyButton: View {
    let label: String
    var systemImage: String? = nil
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.8))
                    .frame(width: 72, height: 72)
                    .shadow(color: GozColors.primaryPurple.opacity(0.06), radius: 8, y: 3)
                
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(GozColors.primaryPurple)
                } else {
                    Text(label)
                        .font(.system(size: 28, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.dark)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("Unlock") {
    AppLockView(onUnlock: {})
}

#Preview("Setup") {
    AppLockView(onUnlock: {}, isSetup: true)
}
