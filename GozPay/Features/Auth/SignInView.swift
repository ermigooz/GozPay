//
//  SignInView.swift
//  GozPay
//
//  Premium light sign-in with frosted glass panels, gradient accents,
//  biometric hero card, staggered animations, and shimmer effects.
//

import AuthenticationServices
import SwiftUI

struct SignInView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var showSignUp = false
    @State private var showForgotPassword = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isPressed = false
    @State private var isSocialLoading = false

    // Entrance
    @State private var heroOffset: CGFloat = 60
    @State private var heroOpacity: Double = 0
    @State private var cardOffset: CGFloat = 50
    @State private var cardOpacity: Double = 0
    @State private var bottomOpacity: Double = 0
    @State private var orbPhase1: CGFloat = 0
    @State private var orbPhase2: CGFloat = 0
    @State private var orbPhase3: CGFloat = 0
    @State private var ringRotation: Double = 0
    @State private var glowPulse: CGFloat = 0.3
    @State private var shimmerPhase: CGFloat = -1.5

    private let authService = AuthService.shared
    private let biometric = BiometricAuthService.shared
    private let socialAuth = SocialAuthService.shared
    var onSignIn: (GozUser) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                lightPremiumBackground

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Logo + greeting
                        heroSection
                            .offset(y: heroOffset)
                            .opacity(heroOpacity)

                        // Glass form card
                        formCard
                            .offset(y: cardOffset)
                            .opacity(cardOpacity)
                            .padding(.horizontal, 24)
                            .padding(.top, 8)

                        Spacer(minLength: 36)

                        // Sign up footer
                        signUpFooter
                            .opacity(bottomOpacity)
                            .padding(.bottom, 44)
                    }
                }
                .dismissKeyboardOnScroll()
            }
            .navigationDestination(isPresented: $showSignUp) {
                SignUpView(onSignUp: onSignIn)
            }
            .sheet(isPresented: $showForgotPassword) {
                ForgotPasswordView()
            }
            .onAppear { runEntrance() }
            .alert("Sign In Failed", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    // MARK: - Light Premium Background

    private var lightPremiumBackground: some View {
        ZStack {
            // Base gradient matching splash / home
            LinearGradient(
                colors: [Color(hex: "FCFBFF"), Color(hex: "F1EDFF"), Color(hex: "FFF6FB")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Animated aurora orbs (same style as splash)
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [GozColors.primaryPurple.opacity(0.18), GozColors.primaryPurple.opacity(0)],
                        center: .center, startRadius: 30, endRadius: 180
                    )
                )
                .frame(width: 360, height: 320)
                .offset(x: -90 + orbPhase1, y: -280)
                .blur(radius: 10)

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [GozColors.electricBlue.opacity(0.12), GozColors.electricBlue.opacity(0)],
                        center: .center, startRadius: 10, endRadius: 150
                    )
                )
                .frame(width: 280, height: 260)
                .offset(x: 110 + orbPhase2, y: -60)
                .blur(radius: 15)

            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: "EC4899").opacity(0.10), Color(hex: "EC4899").opacity(0)],
                        center: .center, startRadius: 10, endRadius: 130
                    )
                )
                .frame(width: 260, height: 240)
                .offset(x: -40 + orbPhase3, y: 360)
                .blur(radius: 15)

            // Noise grain
            NoiseOverlay(opacity: 0.025)
                .ignoresSafeArea()
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 10) {
            AirXLogoView(
                width: 200,
                showsGlassPlate: false,
                compact: true
            )
            .padding(.top, 56)

            Text("Continue managing your transfers")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 44)
        }
        .padding(.bottom, 16)
    }

    // MARK: - Form Card

    private var formCard: some View {
        VStack(spacing: 0) {
            // Social sign-in buttons
            SocialSignInButtonsStack(
                onAppleSignIn: { performAppleSignIn() },
                onGoogleSignIn: { performGoogleSignIn() },
                isLoading: isSocialLoading
            )
            
            // "OR" divider
            HStack(spacing: 16) {
                gradientDivider
                Text(L10n.or)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
                    .textCase(.uppercase)
                gradientDivider
            }
            .padding(.vertical, 18)

            // Biometric row (when available)
            if biometric.isAvailable {
                biometricRow
                    .padding(.bottom, 18)

                HStack(spacing: 16) {
                    gradientDivider
                    Text(L10n.or)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.grayLight)
                        .textCase(.uppercase)
                    gradientDivider
                }
                .padding(.bottom, 18)
            }

            // Fields
            VStack(spacing: 12) {
                SignInField(
                    placeholder: L10n.email,
                    text: $email,
                    icon: "envelope.fill"
                )
                SignInField(
                    placeholder: L10n.password,
                    text: $password,
                    icon: "lock.fill",
                    isSecure: true
                )
            }

            // Forgot password
            HStack {
                Spacer()
                Button {
                    showForgotPassword = true
                } label: {
                    HStack(spacing: 3) {
                        Text(L10n.forgotPassword)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.primaryPurple)
                }
            }
            .padding(.top, 14)

            // Sign in button
            signInButton
                .padding(.top, 22)
        }
        .padding(24)
        .background(
            ZStack {
                // Frosted glass
                RoundedRectangle(cornerRadius: 28)
                    .fill(.ultraThinMaterial)

                // White wash
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.white.opacity(0.55))

                // Subtle gradient tint
                RoundedRectangle(cornerRadius: 28)
                    .fill(
                        LinearGradient(
                            colors: [
                                GozColors.primaryPurple.opacity(0.03),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                // Border
                RoundedRectangle(cornerRadius: 28)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.9),
                                GozColors.primaryPurple.opacity(0.08),
                                Color.white.opacity(0.4)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            }
        )
        .shadow(color: GozColors.primaryPurple.opacity(0.06), radius: 30, y: 15)
        .shadow(color: Color.black.opacity(0.03), radius: 8, y: 4)
    }

    // MARK: - Biometric Row

    private var biometricRow: some View {
        Button {
            performBiometricSignIn()
        } label: {
            HStack(spacing: 0) {
                // Animated ring + icon
                ZStack {
                    // Spinning gradient ring
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [
                                    GozColors.primaryPurple.opacity(0.7),
                                    GozColors.electricBlue.opacity(0.5),
                                    Color(hex: "EC4899").opacity(0.5),
                                    GozColors.primaryPurple.opacity(0.3),
                                    GozColors.primaryPurple.opacity(0.7)
                                ],
                                center: .center
                            ),
                            lineWidth: 2.5
                        )
                        .frame(width: 54, height: 54)
                        .rotationEffect(.degrees(ringRotation))

                    // Inner frosted disc
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.9), Color(hex: "F1EDFF").opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 46, height: 46)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 1)
                        )

                    Image(systemName: biometric.biometricType.iconName)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [GozColors.primaryPurple, GozColors.electricBlue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .shadow(color: GozColors.primaryPurple.opacity(glowPulse), radius: 16)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Sign in with \(biometric.biometricType.displayName)")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    Text("Quick & secure access")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                .padding(.leading, 14)

                Spacer()

                // Arrow chip
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [GozColors.primaryPurple.opacity(0.12), GozColors.primaryPurple.opacity(0.04)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 34, height: 34)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(GozColors.primaryPurple)
                }
            }
            .padding(16)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.65))
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                colors: [GozColors.primaryPurple.opacity(0.03), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [GozColors.primaryPurple.opacity(0.2), Color.white.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .shadow(color: GozColors.primaryPurple.opacity(0.1), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
    }

    private var gradientDivider: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [GozColors.border.opacity(0), GozColors.border, GozColors.border.opacity(0)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 0.5)
    }

    // MARK: - Sign In Button

    private var signInButton: some View {
        Button {
            performSignIn()
        } label: {
            ZStack {
                // Base gradient fill — always visible, just dimmed when disabled
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "7C3AED"),
                                Color(hex: "A855F7"),
                                Color(hex: "D946EF"),
                                Color(hex: "EC4899")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(isDisabled ? 0.35 : 1.0)

                // Glossy top highlight
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isDisabled ? 0.08 : 0.30),
                                Color.white.opacity(0)
                            ],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )

                // Inner light edge (top)
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.4),
                                Color.white.opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
                    .opacity(isDisabled ? 0.3 : 1.0)

                // Shimmer sweep (only when enabled)
                if !isDisabled {
                    Capsule()
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: .clear, location: shimmerPhase - 0.15),
                                    .init(color: Color.white.opacity(0.20), location: shimmerPhase),
                                    .init(color: .clear, location: shimmerPhase + 0.15)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }

                // Content
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    HStack(spacing: 8) {
                        Text(L10n.signIn)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(.white.opacity(isDisabled ? 0.5 : 1.0))
                    .shadow(color: Color.black.opacity(0.15), radius: 1, y: 1)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            // Colored glow beneath
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "7C3AED").opacity(0.5),
                                Color(hex: "D946EF").opacity(0.4),
                                Color(hex: "EC4899").opacity(0.35)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .blur(radius: 16)
                    .offset(y: 10)
                    .opacity(isDisabled ? 0 : 1)
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .disabled(isDisabled || isLoading)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.15)) { isPressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.15)) { isPressed = false } }
        )
    }

    // MARK: - Sign Up Footer

    private var signUpFooter: some View {
        HStack(spacing: 4) {
            Text(L10n.dontHaveAccount)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
            Button {
                showSignUp = true
            } label: {
                HStack(spacing: 2) {
                    Text(L10n.signUp)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(GozColors.primaryPurple)
            }
        }
    }

    // MARK: - Entrance Animations

    private func runEntrance() {
        // Orb drift
        withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) { orbPhase1 = 40 }
        withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true).delay(1)) { orbPhase2 = -30 }
        withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true).delay(2)) { orbPhase3 = 25 }

        // Ring spin
        withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) { ringRotation = 360 }

        // Glow pulse
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) { glowPulse = 0.5 }

        // Button shimmer
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: false).delay(1.5)) { shimmerPhase = 1.5 }

        // Staggered entrance
        withAnimation(.spring(response: 0.7, dampingFraction: 0.8)) {
            heroOffset = 0; heroOpacity = 1
        }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.25)) {
            cardOffset = 0; cardOpacity = 1
        }
        withAnimation(.easeOut(duration: 0.5).delay(0.55)) {
            bottomOpacity = 1
        }
    }

    // MARK: - Logic

    private var isDisabled: Bool { email.isEmpty || password.isEmpty }

    private func performSignIn() {
        isLoading = true
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        Task {
            do {
                let user = try await authService.signIn(email: email, password: password)
                await MainActor.run {
                    isLoading = false
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    #endif
                    onSignIn(user)
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                    #endif
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }

    private func performBiometricSignIn() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        Task {
            let success = await biometric.authenticate(reason: "Sign in to AirX")
            if success {
                await MainActor.run { isLoading = true }
                do {
                    let user = try await authService.signIn(email: "biometric", password: "biometric")
                    await MainActor.run {
                        isLoading = false
                        #if canImport(UIKit)
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        #endif
                        onSignIn(user)
                    }
                } catch {
                    await MainActor.run {
                        isLoading = false
                        errorMessage = "Biometric authentication failed"
                        showError = true
                    }
                }
            }
        }
    }
    
    private func performAppleSignIn() {
        isSocialLoading = true
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        Task {
            do {
                let credential = try await socialAuth.signInWithApple()
                let user = try await authService.signInWithSocial(credential: credential)
                await MainActor.run {
                    isSocialLoading = false
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    #endif
                    onSignIn(user)
                }
            } catch {
                await MainActor.run {
                    isSocialLoading = false
                    if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                        errorMessage = error.localizedDescription
                        showError = true
                    }
                }
            }
        }
    }
    
    private func performGoogleSignIn() {
        isSocialLoading = true
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        Task {
            do {
                let credential = try await socialAuth.signInWithGoogle()
                let user = try await authService.signInWithSocial(credential: credential)
                await MainActor.run {
                    isSocialLoading = false
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    #endif
                    onSignIn(user)
                }
            } catch {
                await MainActor.run {
                    isSocialLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

// MARK: - Clean Sign-In Field (matches reference design)

private struct SignInField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String
    var isSecure: Bool = false

    @State private var isSecureVisible = false
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(isFocused ? GozColors.primaryPurple : GozColors.grayLight)
                .frame(width: 20)

            if isSecure && !isSecureVisible {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.dark)
                    .focused($isFocused)
                    .tint(GozColors.primaryPurple)
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.dark)
                    #if !os(macOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .focused($isFocused)
                    .tint(GozColors.primaryPurple)
            }

            if isSecure {
                Button {
                    isSecureVisible.toggle()
                } label: {
                    Image(systemName: isSecureVisible ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(GozColors.grayLight)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(isFocused ? 0.85 : 0.5))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(
                    isFocused
                    ? GozColors.primaryPurple.opacity(0.35)
                    : Color.black.opacity(0.05),
                    lineWidth: isFocused ? 1.2 : 0.6
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}

// MARK: - Light Text Field (kept for other views)
struct LightTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false

    @State private var isSecureVisible = false
    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: isFocused ? .semibold : .regular))
                    .foregroundColor(isFocused ? GozColors.primaryPurple : GozColors.gray)
                    .frame(width: 24)
                    .animation(.easeInOut(duration: 0.2), value: isFocused)
            }

            if isSecure && !isSecureVisible {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.dark)
                    .focused($isFocused)
                    .tint(GozColors.primaryPurple)
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.dark)
                    #if !os(macOS)
                    .textInputAutocapitalization(.never)
                    #endif
                    .focused($isFocused)
                    .tint(GozColors.primaryPurple)
            }

            if isSecure {
                Button {
                    isSecureVisible.toggle()
                } label: {
                    Image(systemName: isSecureVisible ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(GozColors.grayLight)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                .fill(isFocused ? Color.white : Color(hex: "F8F7FF"))
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .stroke(
                            isFocused ? GozColors.primaryPurple.opacity(0.5) : GozColors.border,
                            lineWidth: isFocused ? 1.5 : 1
                        )
                )
        )
        .shadow(
            color: isFocused ? GozColors.primaryPurple.opacity(0.1) : Color.clear,
            radius: isFocused ? 12 : 0,
            y: isFocused ? 4 : 0
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}

// MARK: - Forgot Password
struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var isSent = false
    
    var body: some View {
        NavigationStack {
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
                    .blur(radius: 80)
                    .offset(y: -200)
                
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 90, height: 90)
                            .shadow(color: GozColors.primaryPurple.opacity(0.15), radius: 20, y: 8)
                        
                        Circle()
                            .stroke(
                                AngularGradient(
                                    colors: [GozColors.primaryPurple, GozColors.accentPurple, GozColors.primaryPurple],
                                    center: .center
                                ),
                                lineWidth: 1.5
                            )
                            .frame(width: 90, height: 90)
                        
                        Image(systemName: isSent ? "checkmark.circle.fill" : "lock.rotation")
                            .font(.system(size: 32))
                            .foregroundStyle(
                                isSent
                                ? LinearGradient(colors: [GozColors.success, GozColors.success], startPoint: .top, endPoint: .bottom)
                                : LinearGradient(colors: [GozColors.primaryPurple, GozColors.accentPurple], startPoint: .top, endPoint: .bottom)
                            )
                    }
                    .padding(.top, 40)
                    
                    Text(isSent ? "Check Your Email" : "Reset Password")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    
                    Text(isSent
                         ? "We've sent password reset instructions to your email address."
                         : "Enter your email address and we'll send you instructions to reset your password.")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                    
                    if !isSent {
                        LightTextField(
                            placeholder: "Email address",
                            text: $email,
                            icon: "envelope.fill"
                        )
                        .padding(.horizontal, 24)
                        
                        GozPrimaryButton(title: "Send Reset Link", isDisabled: email.isEmpty) {
                            withAnimation {
                                isSent = true
                            }
                        }
                        .padding(.horizontal, 24)
                    } else {
                        GozPrimaryButton(title: "Done") {
                            dismiss()
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(GozColors.grayLight)
                    }
                }
            }
        }
    }
}

#Preview {
    SignInView(onSignIn: { _ in })
}
