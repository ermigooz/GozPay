//
//  OTPVerificationView.swift
//  GozPay
//
//  OTP code entry for email/phone verification after sign-up
//

import SwiftUI

struct OTPVerificationView: View {
    let destination: String // email or phone
    let isEmail: Bool
    var onVerified: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var code: [String] = Array(repeating: "", count: 6)
    @FocusState private var focusedIndex: Int?
    @State private var isVerifying = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var resendCountdown = 30
    @State private var canResend = false
    @State private var timerActive = true

    private let authService = AuthService.shared
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Circle()
                .fill(GozColors.primaryPurple.opacity(0.08))
                .frame(width: 250, height: 250)
                .blur(radius: 90)
                .offset(x: 80, y: -300)
            
            VStack(spacing: 32) {
                // Header icon
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 80, height: 80)
                        .shadow(color: GozColors.primaryPurple.opacity(0.15), radius: 20, y: 8)
                    
                    Image(systemName: isEmail ? "envelope.badge" : "phone.badge.checkmark")
                        .font(.system(size: 28))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [GozColors.primaryPurple, GozColors.accentPurple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .padding(.top, 40)
                
                // Title
                VStack(spacing: 8) {
                    Text("Verify Your \(isEmail ? "Email" : "Phone")")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    
                    Text("We sent a 6-digit code to")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                    
                    Text(maskedDestination)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.primaryPurple)
                }
                
                // OTP Fields
                HStack(spacing: 10) {
                    ForEach(0..<6, id: \.self) { index in
                        OTPDigitField(
                            text: $code[index],
                            isFocused: focusedIndex == index
                        )
                        .focused($focusedIndex, equals: index)
                        .onChange(of: code[index]) { _, newValue in
                            if newValue.count > 1 {
                                // Handle paste
                                let digits = Array(newValue.prefix(6 - index))
                                for (i, digit) in digits.enumerated() {
                                    if index + i < 6 {
                                        code[index + i] = String(digit)
                                    }
                                }
                                focusedIndex = min(index + digits.count, 5)
                            } else if newValue.count == 1 {
                                if index < 5 {
                                    focusedIndex = index + 1
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                if showError {
                    Text(errorMessage)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.danger)
                }
                
                // Verify button
                Button {
                    verifyCode()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .fill(isComplete ? GozColors.primaryGradient : LinearGradient(colors: [GozColors.grayLight.opacity(0.5)], startPoint: .leading, endPoint: .trailing))
                        
                        if isVerifying {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Verify")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(isComplete ? .white : GozColors.gray)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                }
                .disabled(!isComplete || isVerifying)
                .padding(.horizontal, 24)
                
                // Resend
                HStack(spacing: 4) {
                    Text("Didn't receive the code?")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                    
                    if canResend {
                        Button("Resend") {
                            resendCode()
                        }
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.primaryPurple)
                    } else {
                        Text("Resend in \(resendCountdown)s")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(GozColors.grayLight)
                    }
                }
                
                Spacer()
            }
        }
        .onAppear {
            focusedIndex = 0
            startCountdown()
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(GozColors.grayLight)
                }
            }
        }
    }
    
    // MARK: - Computed
    
    private var isComplete: Bool {
        code.allSatisfy { !$0.isEmpty }
    }
    
    private var fullCode: String {
        code.joined()
    }
    
    private var maskedDestination: String {
        if isEmail {
            let parts = destination.split(separator: "@")
            guard parts.count == 2 else { return destination }
            let name = parts[0]
            let domain = parts[1]
            let maskedName = name.prefix(2) + String(repeating: "*", count: max(0, name.count - 2))
            return maskedName + "@" + domain
        } else {
            guard destination.count > 4 else { return destination }
            return String(repeating: "*", count: destination.count - 4) + destination.suffix(4)
        }
    }
    
    // MARK: - Actions
    
    private func verifyCode() {
        isVerifying = true
        showError = false

        Task {
            do {
                try await authService.verifyOTP(
                    code: fullCode,
                    destination: destination,
                    isEmail: isEmail
                )

                await MainActor.run {
                    isVerifying = false
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    #endif
                    onVerified()
                }
            } catch {
                await MainActor.run {
                    isVerifying = false
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                    #endif
                    errorMessage = error.localizedDescription
                    showError = true
                    code = Array(repeating: "", count: 6)
                    focusedIndex = 0
                }
            }
        }
    }
    
    private func resendCode() {
        canResend = false
        resendCountdown = 30
        startCountdown()
        ToastManager.shared.success("Code resent", message: "Check your \(isEmail ? "email" : "phone")")
    }
    
    private func startCountdown() {
        timerActive = true
        Task {
            while resendCountdown > 0 && timerActive {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await MainActor.run {
                    resendCountdown -= 1
                    if resendCountdown <= 0 {
                        canResend = true
                        timerActive = false
                    }
                }
            }
        }
    }
}

// MARK: - OTP Digit Field

struct OTPDigitField: View {
    @Binding var text: String
    let isFocused: Bool
    
    var body: some View {
        TextField("", text: $text)
            .font(.system(size: 24, weight: .bold, design: .rounded))
            .foregroundColor(GozColors.dark)
            .multilineTextAlignment(.center)
            .frame(width: 48, height: 56)
            #if !os(macOS)
            .keyboardType(.numberPad)
            #endif
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(isFocused ? Color.white : Color(hex: "F8F7FF"))
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .stroke(
                                isFocused ? GozColors.primaryPurple : GozColors.border,
                                lineWidth: isFocused ? 2 : 1
                            )
                    )
            )
            .shadow(
                color: isFocused ? GozColors.primaryPurple.opacity(0.15) : Color.clear,
                radius: isFocused ? 8 : 0,
                y: isFocused ? 3 : 0
            )
    }
}

#Preview {
    NavigationStack {
        OTPVerificationView(
            destination: "abebe@example.com",
            isEmail: true,
            onVerified: {}
        )
    }
}
