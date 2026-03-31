//
//  SignUpView.swift
//  GozPay
//
//  Premium light multi-step sign up with elegant cards
//

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentStep = 0
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var selectedCountry: SendingCountry?
    @State private var agreedToTerms = false
    @State private var agreedToPrivacy = false
    @State private var isLoading = false
    @State private var showCountryPicker = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showOTP = false
    @State private var pendingUser: GozUser?
    
    private let authService = AuthService.shared
    var onSignUp: (GozUser) -> Void
    
    private let totalSteps = 3
    
    var body: some View {
        ZStack {
            // Light background
            LinearGradient(
                colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Soft orbs
            Circle()
                .fill(GozColors.primaryPurple.opacity(0.08))
                .frame(width: 250, height: 250)
                .blur(radius: 90)
                .offset(x: -100, y: -300)
            
            Circle()
                .fill(GozColors.electricBlue.opacity(0.06))
                .frame(width: 200, height: 200)
                .blur(radius: 70)
                .offset(x: 120, y: 200)
            
            VStack(spacing: 0) {
                // Progress bar
                VStack(spacing: 8) {
                    HStack(spacing: 4) {
                        ForEach(0..<totalSteps, id: \.self) { step in
                            Capsule()
                                .fill(
                                    step <= currentStep
                                    ? LinearGradient(colors: [GozColors.primaryPurple, GozColors.accentPurple], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [GozColors.border], startPoint: .leading, endPoint: .trailing)
                                )
                                .frame(height: 4)
                                .shadow(color: step <= currentStep ? GozColors.primaryPurple.opacity(0.4) : .clear, radius: 4, y: 0)
                                .animation(.spring(response: 0.4), value: currentStep)
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    Text(L10n.stepOf.localized(with: currentStep + 1, totalSteps))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                .padding(.top, 16)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        switch currentStep {
                        case 0: personalInfoStep
                        case 1: accountSecurityStep
                        case 2: complianceStep
                        default: EmptyView()
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 120)
                }
                .dismissKeyboardOnScroll()
                
                // Bottom action
                VStack(spacing: 12) {
                    if currentStep < totalSteps - 1 {
                        GozPrimaryButton(
                            title: L10n.continueBtn,
                            icon: "arrow.right",
                            isDisabled: !isStepValid
                        ) {
                            withAnimation(.spring(response: 0.4)) {
                                currentStep += 1
                            }
                        }
                    } else {
                        GozPrimaryButton(
                            title: L10n.createAccount,
                            icon: "checkmark.circle.fill",
                            isLoading: isLoading,
                            isDisabled: !isStepValid
                        ) {
                            createAccount()
                        }
                    }
                    
                    if currentStep > 0 {
                        Button {
                            withAnimation(.spring(response: 0.4)) {
                                currentStep -= 1
                            }
                        } label: {
                            Text(L10n.back)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(GozColors.primaryPurple)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 20)
                                .background(
                                    Capsule()
                                        .fill(Color.white)
                                        .shadow(color: GozColors.primaryPurple.opacity(0.1), radius: 8, y: 2)
                                )
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
                .background(
                    Rectangle()
                        .fill(Color(hex: "F5F3FF").opacity(0.95))
                        .blur(radius: 10)
                        .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .navigationTitle(L10n.createAccountTitle)
        .inlineNavigationBar()
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerView(selectedCountry: $selectedCountry)
        }
        .alert(L10n.signUpFailed, isPresented: $showError) {
            Button(L10n.ok, role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .sheet(isPresented: $showOTP) {
            NavigationStack {
                OTPVerificationView(
                    destination: email,
                    isEmail: true
                ) {
                    if let user = pendingUser {
                        showOTP = false
                        onSignUp(user)
                    }
                }
            }
        }
    }
    
    // MARK: - Step 1: Personal Info
    private var personalInfoStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.personalInformation)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(L10n.personalInformationDesc)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            VStack(spacing: 16) {
                LightTextField(placeholder: L10n.firstName, text: $firstName, icon: "person.fill")
                LightTextField(placeholder: L10n.lastName, text: $lastName, icon: "person.fill")
                LightTextField(placeholder: L10n.emailAddress, text: $email, icon: "envelope.fill")
                LightTextField(placeholder: L10n.phoneNumber, text: $phone, icon: "phone.fill")
            }
            .padding(16)
            .gozGlass(cornerRadius: GozShapes.radiusLarge)
            
            // Country selector
            Button {
                showCountryPicker = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "globe")
                        .font(.system(size: 15))
                        .foregroundColor(GozColors.gray)
                        .frame(width: 24)
                    
                    if let country = selectedCountry {
                        HStack(spacing: 8) {
                            FlagImage(country.code, size: 22)
                            Text(country.name)
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .foregroundColor(GozColors.dark)
                        }
                    } else {
                        Text(L10n.selectYourCountry)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundColor(GozColors.gray)
                    }
                    
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(GozColors.gray)
                }
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(Color(hex: "F8F7FF"))
                        .overlay(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .stroke(GozColors.border, lineWidth: 1)
                        )
                )
            }
        }
    }
    
    // MARK: - Step 2: Account Security
    private var accountSecurityStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.secureYourAccount)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(L10n.secureYourAccountDesc)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            LightTextField(placeholder: L10n.password, text: $password, icon: "lock.fill", isSecure: true)
            
            // Password strength indicator
            LightPasswordStrengthView(password: password)
            
            LightTextField(
                placeholder: L10n.confirmPassword,
                text: $confirmPassword,
                icon: "lock.fill",
                isSecure: true
            )
            
            if !confirmPassword.isEmpty && password != confirmPassword {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 11))
                    Text(L10n.passwordsDontMatch)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundColor(GozColors.danger)
            }
            
            // Security info
            VStack(alignment: .leading, spacing: 10) {
                LightSecurityRow(icon: "lock.shield.fill", text: "256-bit AES encryption")
                LightSecurityRow(icon: "faceid", text: "Biometric authentication supported")
                LightSecurityRow(icon: "key.fill", text: "Two-factor authentication available")
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(GozColors.primaryPurple.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .stroke(GozColors.primaryPurple.opacity(0.12), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Step 3: Compliance & Agreement
    private var complianceStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.legalCompliance)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(L10n.requiredForCompliance)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            // Compliance badges
            VStack(spacing: 10) {
                LightComplianceBadge(icon: "building.columns.fill", title: "FinCEN Registered", subtitle: "Money Services Business (MSB)")
                LightComplianceBadge(icon: "shield.checkered", title: "AML/KYC Compliant", subtitle: "Anti-Money Laundering verified")
                LightComplianceBadge(icon: "checkmark.seal.fill", title: "NBE Licensed", subtitle: "National Bank of Ethiopia authorized")
                LightComplianceBadge(icon: "lock.doc.fill", title: "PCI DSS", subtitle: "Payment Card Industry compliant")
            }
            .gozShimmer()
            
            Rectangle()
                .fill(GozColors.border)
                .frame(height: 0.5)
            
            // Terms agreement
            Toggle(isOn: $agreedToTerms) {
                Text(L10n.termsAgreement)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.dark.opacity(0.7))
            }
            .toggleStyle(LightCheckboxToggleStyle())
            
            Toggle(isOn: $agreedToPrivacy) {
                Text(L10n.privacyAgreement)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.dark.opacity(0.7))
            }
            .toggleStyle(LightCheckboxToggleStyle())
            
            // Notice
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(GozColors.info)
                    .font(.system(size: 14))
                Text(L10n.identityNotice)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusSmall)
                    .fill(GozColors.info.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusSmall)
                            .stroke(GozColors.info.opacity(0.15), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Validation
    private var isStepValid: Bool {
        switch currentStep {
        case 0:
            return !firstName.isEmpty && !lastName.isEmpty && !email.isEmpty && !phone.isEmpty && selectedCountry != nil
        case 1:
            return password.count >= 8 && password == confirmPassword
        case 2:
            return agreedToTerms && agreedToPrivacy
        default:
            return false
        }
    }
    
    private func createAccount() {
        isLoading = true
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        Task {
            do {
                let user = try await authService.signUp(
                    firstName: firstName,
                    lastName: lastName,
                    email: email,
                    phone: phone,
                    password: password,
                    country: selectedCountry?.code ?? "US"
                )
                await MainActor.run {
                    isLoading = false
                    pendingUser = user
                    showOTP = true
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
}

// MARK: - Light Supporting Views
struct LightPasswordStrengthView: View {
    let password: String
    
    private var strength: Int {
        var score = 0
        if password.count >= 8 { score += 1 }
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil { score += 1 }
        if password.rangeOfCharacter(from: .decimalDigits) != nil { score += 1 }
        if password.rangeOfCharacter(from: .punctuationCharacters) != nil ||
           password.rangeOfCharacter(from: .symbols) != nil { score += 1 }
        return score
    }
    
    private var strengthLabel: String {
        switch strength {
        case 0: return "Very Weak"
        case 1: return "Weak"
        case 2: return "Fair"
        case 3: return "Strong"
        case 4: return "Very Strong"
        default: return ""
        }
    }
    
    private var strengthColor: Color {
        switch strength {
        case 0, 1: return GozColors.danger
        case 2: return GozColors.warning
        case 3, 4: return GozColors.success
        default: return GozColors.border
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { index in
                    Capsule()
                        .fill(index < strength ? strengthColor : GozColors.border)
                        .frame(height: 4)
                }
            }
            if !password.isEmpty {
                Text(strengthLabel)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(strengthColor)
            }
        }
    }
}

struct LightSecurityRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(GozColors.primaryPurple)
                .frame(width: 20)
            Text(text)
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
        }
    }
}

struct LightComplianceBadge: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(GozColors.success.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundColor(GozColors.success)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(subtitle)
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(GozColors.success)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                .fill(Color.white)
                .shadow(color: GozColors.success.opacity(0.08), radius: 8, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .stroke(GozColors.success.opacity(0.15), lineWidth: 0.5)
                )
        )
    }
}

struct LightCheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                configuration.isOn.toggle()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(configuration.isOn ? GozColors.primaryPurple : GozColors.border, lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    
                    if configuration.isOn {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(GozColors.primaryGradient)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.top, 2)
            
            configuration.label
        }
    }
}

// MARK: - Country Picker
struct CountryPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCountry: SendingCountry?
    @State private var searchText = ""
    
    private var filteredCountries: [SendingCountry] {
        if searchText.isEmpty {
            return SendingCountry.supportedCountries
        }
        return SendingCountry.supportedCountries.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            List(filteredCountries) { country in
                Button {
                    selectedCountry = country
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        FlagImage(country.code, size: 32)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(country.name)
                                .font(GozTypography.bodyMedium())
                                .foregroundColor(GozColors.dark)
                            Text(country.currencyCode)
                                .font(GozTypography.caption())
                                .foregroundColor(GozColors.gray)
                        }
                        
                        Spacer()
                        
                        if selectedCountry?.id == country.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GozColors.primaryPurple)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .searchable(text: $searchText, prompt: "Search countries")
            .navigationTitle("Select Country")
            .inlineNavigationBar()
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
    NavigationStack {
        SignUpView(onSignUp: { _ in })
    }
}
