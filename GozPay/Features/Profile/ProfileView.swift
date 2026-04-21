//
//  ProfileView.swift
//  GozPay
//
//  Premium light profile with fully developed content sections
//

import SwiftUI

struct ProfileView: View {
    @Environment(LocalizationManager.self) private var localizationManager
    @Environment(AppStateManager.self) private var appState
    let user: GozUser?
    var onSignOut: () -> Void
    var onTabSwitch: ((TabItem) -> Void)?
    
    /// Always-available user – falls back to demo data so the profile never shows "?" / "User"
    private var resolvedUser: GozUser {
        user ?? AppStateManager.demoUser
    }
    
    @State private var showSignOutAlert = false
    @State private var showLanguagePicker = false
    @State private var showKYC = false
    @State private var avatarScale: CGFloat = 0.8
    
    // Sheet states for detail views
    @State private var showPersonalInfo = false
    @State private var showCountryCurrency = false
    @State private var showNotifications = false
    @State private var showPaymentMethods = false
    @State private var showTransferLimits = false
    @State private var showChangePassword = false
    @State private var showBiometric = false
    @State private var showTwoFactor = false
    @State private var showActiveSessions = false
    @State private var showHelpCenter = false
    @State private var showReferFriend = false
    @State private var showRecipientsList = false
    
    var body: some View {
        NavigationStack {
            ZStack {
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
                    .offset(x: 80, y: -350)
                
                Circle()
                    .fill(GozColors.accentPurple.opacity(0.06))
                    .frame(width: 200, height: 200)
                    .blur(radius: 70)
                    .offset(x: -60, y: -200)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        profileHeader
                        transferStatsRow
                        kycStatusCard
                        accountSection
                        securitySection
                        legalSection
                        supportSection
                        
                        // Sign out
                        Button {
                            showSignOutAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 15))
                                Text(L10n.signOut)
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(GozColors.danger)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                    .fill(GozColors.danger.opacity(0.06))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                            .stroke(GozColors.danger.opacity(0.2), lineWidth: 1)
                                    )
                            )
                        }
                        .padding(.horizontal, 24)
                        
                        // App version
                        VStack(spacing: 4) {
                            Text("AirX v1.0.0")
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(GozColors.grayLight)
                            Text(L10n.poweredByGoozam)
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundColor(GozColors.grayLight)
                        }
                        .padding(.bottom, 120)
                    }
                }
            }
            .navigationTitle(L10n.profileTitle)
            .alert(L10n.signOut, isPresented: $showSignOutAlert) {
                Button(L10n.cancel, role: .cancel) { }
                Button(L10n.signOut, role: .destructive) {
                    onSignOut()
                }
            } message: {
                Text(L10n.signOutConfirm)
            }
            .sheet(isPresented: $showLanguagePicker) {
                LanguagePickerView()
            }
            .sheet(isPresented: $showKYC) {
                KYCVerificationView()
            }
            .sheet(isPresented: $showPersonalInfo) {
                PersonalInfoSheet(user: resolvedUser)
            }
            .sheet(isPresented: $showCountryCurrency) {
                CountryCurrencySheet(user: resolvedUser)
            }
            .sheet(isPresented: $showNotifications) {
                NotificationsSheet()
            }
            .sheet(isPresented: $showPaymentMethods) {
                PaymentMethodsSheet()
            }
            .sheet(isPresented: $showTransferLimits) {
                TransferLimitsSheet(user: resolvedUser)
            }
            .sheet(isPresented: $showChangePassword) {
                ChangePasswordSheet()
            }
            .sheet(isPresented: $showBiometric) {
                BiometricSheet()
            }
            .sheet(isPresented: $showTwoFactor) {
                TwoFactorSheet()
            }
            .sheet(isPresented: $showActiveSessions) {
                ActiveSessionsSheet()
            }
            .sheet(isPresented: $showHelpCenter) {
                HelpCenterSheet()
            }
            .sheet(isPresented: $showReferFriend) {
                ReferFriendSheet()
            }
            .sheet(isPresented: $showRecipientsList) {
                NavigationStack {
                    RecipientsView()
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    avatarScale = 1.0
                }
            }
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                // Glow ring
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [GozColors.primaryPurple, GozColors.accentPurple, GozColors.electricBlue, GozColors.primaryPurple],
                            center: .center
                        ),
                        lineWidth: 2.5
                    )
                    .frame(width: 96, height: 96)
                    .blur(radius: 3)
                
                Circle()
                    .fill(GozColors.primaryGradient)
                    .frame(width: 88, height: 88)
                    .shadow(color: GozColors.primaryPurple.opacity(0.3), radius: 15, y: 6)
                
                Text(initials)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Edit badge
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 30, height: 30)
                        .shadow(color: GozColors.primaryPurple.opacity(0.15), radius: 6, y: 2)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 11))
                        .foregroundColor(GozColors.primaryPurple)
                }
                .offset(x: 32, y: 32)
            }
            .scaleEffect(avatarScale)
            
            VStack(spacing: 4) {
                Text(resolvedUser.fullName)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(resolvedUser.email)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
                
                // Member since
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 10))
                    Text(L10n.memberSince.localized(with: memberSinceText))
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                }
                .foregroundColor(GozColors.grayLight)
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .gozGlass(cornerRadius: GozShapes.radiusXL)
        .overlay(
            NoiseOverlay(opacity: 0.03)
                .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL))
        )
        .gozElevatedShadow()
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }
    
    // MARK: - Transfer Stats Row
    private var transferStatsRow: some View {
        HStack(spacing: 12) {
            Button {
                onTabSwitch?(.history)
            } label: {
                ProfileStatCard(
                    icon: "paperplane.fill",
                    value: "24",
                    label: L10n.transfers,
                    color: GozColors.primaryPurple
                )
            }
            .buttonStyle(.plain)
            
            Button {
                // Navigate to recipients — no dedicated tab, open via sheet
                showRecipientsList = true
            } label: {
                ProfileStatCard(
                    icon: "person.2.fill",
                    value: "6",
                    label: L10n.recipients,
                    color: GozColors.info
                )
            }
            .buttonStyle(.plain)
            
            Button {
                onTabSwitch?(.history)
            } label: {
                ProfileStatCard(
                    icon: "dollarsign.circle.fill",
                    value: "$8.4K",
                    label: "Total Sent",
                    color: GozColors.success
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
    }
    
    // MARK: - KYC Status
    private var kycStatusCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(kycColor.opacity(0.1))
                    .frame(width: 48, height: 48)
                Image(systemName: kycIcon)
                    .font(.system(size: 20))
                    .foregroundColor(kycColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.identityVerification)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(kycStatusText)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(kycColor)
            }
            
            Spacer()
            
            if resolvedUser.kycStatus != .verified {
                Button { showKYC = true } label: {
                    Text(L10n.verify)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(GozColors.primaryGradient))
                        .gozShimmer()
                }
            } else {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 24))
                    .foregroundColor(GozColors.success)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                .fill(Color.white)
                .shadow(color: kycColor.opacity(0.08), radius: 10, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                        .stroke(kycColor.opacity(0.15), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, 24)
    }
    
    // MARK: - Sections
    private var accountSection: some View {
        LightProfileSection(title: L10n.account.uppercased()) {
            LightMenuItem(icon: "person.fill", label: L10n.personalInformation, color: GozColors.primaryPurple, detail: resolvedUser.fullName) { showPersonalInfo = true }
            LightMenuItem(icon: "globe", label: L10n.countryCurrency, color: GozColors.info, detail: appState.selectedCurrencyCode) { showCountryCurrency = true }
            LightMenuItem(
                icon: "character.bubble.fill",
                label: L10n.language,
                color: GozColors.accentPurple,
                detail: localizationManager.currentLanguage.nativeName
            ) {
                showLanguagePicker = true
            }
            LightMenuItem(icon: "bell.fill", label: L10n.notifications, color: GozColors.warning, detail: L10n.notificationsOn) { showNotifications = true }
            LightMenuItem(icon: "banknote.fill", label: L10n.paymentMethods, color: GozColors.success, detail: L10n.twoCards) { showPaymentMethods = true }
            LightMenuItem(icon: "arrow.up.arrow.down", label: L10n.transferLimits, color: GozColors.accentPurple, detail: L10n.dailyLimitShort) { showTransferLimits = true }
        }
    }
    
    private var securitySection: some View {
        LightProfileSection(title: L10n.security.uppercased()) {
            LightMenuItem(icon: "lock.fill", label: L10n.changePassword, color: GozColors.danger) { showChangePassword = true }
            LightMenuItem(icon: "faceid", label: L10n.biometricLogin, color: GozColors.primaryPurple, detail: L10n.yes) { showBiometric = true }
            LightMenuItem(icon: "key.fill", label: L10n.twoFactorAuth, color: GozColors.success, detail: L10n.yes) { showTwoFactor = true }
            LightMenuItem(icon: "iphone.and.arrow.forward", label: L10n.activeSessions, color: GozColors.info, detail: "2") { showActiveSessions = true }
        }
    }
    
    private var legalSection: some View {
        LightProfileSection(title: L10n.legalCompliance.uppercased()) {
            LightMenuItem(icon: "doc.text.fill", label: L10n.termsOfService, color: GozColors.grayLight) { openURL("https://airx.app/terms") }
            LightMenuItem(icon: "hand.raised.fill", label: L10n.privacyPolicy, color: GozColors.info) { openURL("https://airx.app/privacy") }
            LightMenuItem(icon: "shield.checkered", label: L10n.amlPolicy, color: GozColors.success) { openURL("https://airx.app/aml-policy") }
            LightMenuItem(icon: "building.columns.fill", label: L10n.regulatoryLicenses, color: GozColors.accentPurple) { openURL("https://airx.app/licenses") }
            LightMenuItem(icon: "exclamationmark.triangle.fill", label: L10n.ofacCompliance, color: GozColors.warning) { openURL("https://airx.app/ofac") }
        }
    }
    
    private var supportSection: some View {
        LightProfileSection(title: L10n.support.uppercased()) {
            LightMenuItem(icon: "questionmark.circle.fill", label: L10n.helpCenter, color: GozColors.info) { showHelpCenter = true }
            LightMenuItem(icon: "bubble.left.fill", label: L10n.chatSupport, color: GozColors.success) {
                openURL("mailto:support@airx.app?subject=AirX%20Support%20Request")
            }
            LightMenuItem(icon: "star.fill", label: L10n.rateUs, color: GozColors.warning) {
                // Opens App Store review page (placeholder App ID)
                openURL("https://apps.apple.com/app/id0000000000?action=write-review")
            }
            LightMenuItem(icon: "person.2.fill", label: L10n.referFriend, color: GozColors.primaryPurple) { showReferFriend = true }
        }
    }
    
    private func openURL(_ urlString: String) {
        #if canImport(UIKit)
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
        #endif
    }
    
    // MARK: - Helpers
    private var initials: String {
        String(resolvedUser.firstName.prefix(1)) + String(resolvedUser.lastName.prefix(1))
    }
    
    private var memberSinceText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: resolvedUser.createdAt)
    }
    
    private var kycColor: Color {
        switch resolvedUser.kycStatus {
        case .verified: return GozColors.success
        case .pending: return GozColors.warning
        case .rejected: return GozColors.danger
        default: return GozColors.grayLight
        }
    }
    
    private var kycIcon: String {
        switch resolvedUser.kycStatus {
        case .verified: return "checkmark.shield.fill"
        case .pending: return "clock.fill"
        case .rejected: return "xmark.shield.fill"
        default: return "shield.fill"
        }
    }
    
    private var kycStatusText: String {
        switch resolvedUser.kycStatus {
        case .verified: return "Verified - Full access"
        case .pending: return "Verification in progress"
        case .rejected: return "Verification failed - Please retry"
        default: return "Not verified - Limited access"
        }
    }
}

// MARK: - Profile Stat Card
struct ProfileStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(GozColors.dark)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(GozColors.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .gozTintedGlass(tint: color, cornerRadius: GozShapes.radiusLarge)
        .gozCardShadow()
    }
}

// MARK: - Light Profile Section
struct LightProfileSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2)
                .foregroundColor(GozColors.gray)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                content
            }
            .gozGlass(cornerRadius: GozShapes.radiusLarge)
            .gozCardShadow()
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Light Menu Item
struct LightMenuItem: View {
    let icon: String
    let label: String
    let color: Color
    var detail: String? = nil
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.1))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(color)
                }
                
                Text(label)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(GozColors.dark)
                
                Spacer()
                
                if let detail = detail {
                    Text(detail)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(GozColors.grayLight)
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(GozColors.grayLight)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - Personal Info Sheet
struct PersonalInfoSheet: View {
    let user: GozUser?
    @Environment(\.dismiss) private var dismiss
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var phone: String = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(GozColors.primaryGradient)
                                .frame(width: 80, height: 80)
                                .shadow(color: GozColors.primaryPurple.opacity(0.3), radius: 12, y: 4)
                            Text(String((user?.firstName.prefix(1) ?? "?")) + String((user?.lastName.prefix(1) ?? "")))
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                        .padding(.top, 12)
                        
                        // Form fields
                        VStack(spacing: 16) {
                            ProfileFormField(label: "First Name", value: $firstName, icon: "person.fill")
                            ProfileFormField(label: "Last Name", value: $lastName, icon: "person.fill")
                            
                            // Email (read-only)
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Email")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundColor(GozColors.gray)
                                HStack(spacing: 10) {
                                    Image(systemName: "envelope.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(GozColors.grayLight)
                                    Text(user?.email ?? "")
                                        .font(.system(size: 14, design: .rounded))
                                        .foregroundColor(GozColors.gray)
                                    Spacer()
                                    Image(systemName: "lock.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(GozColors.grayLight)
                                }
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .fill(GozColors.border.opacity(0.3))
                                )
                            }
                            
                            ProfileFormField(label: "Phone Number", value: $phone, icon: "phone.fill")
                        }
                        .padding(20)
                        .gozGlass(cornerRadius: GozShapes.radiusXL)
                        .gozElevatedShadow()
                        .padding(.horizontal, 24)
                        
                        // Save button
                        Button {
                            dismiss()
                        } label: {
                            Text("Save Changes")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .fill(GozColors.primaryGradient)
                                )
                                .gozElevatedShadow()
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
            .navigationTitle("Personal Information")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                firstName = user?.firstName ?? ""
                lastName = user?.lastName ?? ""
                phone = user?.phone ?? ""
            }
        }
    }
}

// MARK: - Profile Form Field
struct ProfileFormField: View {
    let label: String
    @Binding var value: String
    var icon: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(GozColors.gray)
            HStack(spacing: 10) {
                if !icon.isEmpty {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(GozColors.primaryPurple)
                }
                TextField(label, text: $value)
                    .font(.system(size: 14, design: .rounded))
                    .foregroundColor(GozColors.dark)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .stroke(GozColors.border, lineWidth: 0.5)
                    )
            )
        }
    }
}

// MARK: - Country & Currency Sheet
struct CountryCurrencySheet: View {
    let user: GozUser?
    @Environment(\.dismiss) private var dismiss
    @Environment(AppStateManager.self) private var appState
    @State private var selectedCountry: String = "US"
    @State private var searchText: String = ""
    
    private var selectedCountryData: SendingCountry? {
        SendingCountry.supportedCountries.first(where: { $0.code == selectedCountry })
    }
    
    private var filteredCountries: [SendingCountry] {
        if searchText.isEmpty {
            return SendingCountry.supportedCountries
        }
        let query = searchText.lowercased()
        return SendingCountry.supportedCountries.filter {
            $0.name.lowercased().contains(query) ||
            $0.currencyCode.lowercased().contains(query) ||
            $0.code.lowercased().contains(query)
        }
    }
    
    private var groupedCountries: [(region: String, countries: [SendingCountry])] {
        var groups: [String: [SendingCountry]] = [:]
        for country in filteredCountries {
            groups[country.region, default: []].append(country)
        }
        let order = ["North America", "Europe", "Middle East", "Oceania", "Africa", "Asia", "South America", "Other"]
        return order.compactMap { region in
            guard let countries = groups[region], !countries.isEmpty else { return nil }
            return (region: region, countries: countries)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Transfer route header
                        transferRouteCard
                        
                        // Search bar
                        searchBar
                        
                        // Country count
                        HStack {
                            Text("\(filteredCountries.count) countries available")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(GozColors.gray)
                            Spacer()
                        }
                        .padding(.horizontal, 28)
                        
                        // Grouped country list
                        ForEach(groupedCountries, id: \.region) { group in
                            VStack(alignment: .leading, spacing: 10) {
                                // Region header
                                HStack(spacing: 6) {
                                    Image(systemName: regionIcon(for: group.region))
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundColor(GozColors.primaryPurple)
                                    Text(group.region.uppercased())
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .tracking(1.5)
                                        .foregroundColor(GozColors.gray)
                                }
                                .padding(.horizontal, 28)
                                
                                VStack(spacing: 0) {
                                    ForEach(group.countries) { country in
                                        CountryRow(
                                            country: country,
                                            isSelected: selectedCountry == country.code
                                        ) {
                                            withAnimation(.spring(response: 0.3)) {
                                                selectedCountry = country.code
                                            }
                                        }
                                    }
                                }
                                .gozGlass(cornerRadius: GozShapes.radiusLarge)
                                .gozCardShadow()
                                .padding(.horizontal, 24)
                            }
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Country & Currency")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                selectedCountry = appState.selectedCountryCode
            }
            .onDisappear {
                appState.selectedCountryCode = selectedCountry
            }
        }
    }
    
    // MARK: - Transfer Route Card
    private var transferRouteCard: some View {
        VStack(spacing: 0) {
            // Sending from
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(GozColors.primaryPurple.opacity(0.1))
                        .frame(width: 52, height: 52)
                    FlagImage(selectedCountry, size: 40)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("SENDING FROM")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.5)
                        .foregroundColor(GozColors.grayLight)
                    Text(selectedCountryData?.name ?? "")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    Text("\(selectedCountryData?.currencyCode ?? "") (\(selectedCountryData?.currencySymbol ?? ""))")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(GozColors.success)
            }
            .padding(18)
            
            // Connector
            HStack {
                Rectangle()
                    .fill(GozColors.border)
                    .frame(width: 1, height: 20)
                    .padding(.leading, 44)
                
                Spacer()
                
                // Arrow badge
                ZStack {
                    Capsule()
                        .fill(GozColors.primaryPurple.opacity(0.08))
                        .frame(width: 80, height: 24)
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down")
                            .font(.system(size: 9, weight: .bold))
                        Text("to")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(GozColors.primaryPurple)
                }
                
                Spacer()
            }
            
            // Sending to (Ethiopia - locked)
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(GozColors.success.opacity(0.1))
                        .frame(width: 52, height: 52)
                    FlagImage("ET", size: 40)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("SENDING TO")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.5)
                        .foregroundColor(GozColors.grayLight)
                    Text("Ethiopia")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    Text("ETB - Ethiopian Birr")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                
                Spacer()
                
                Image(systemName: "lock.fill")
                    .font(.system(size: 14))
                    .foregroundColor(GozColors.grayLight)
            }
            .padding(18)
        }
        .gozGlass(cornerRadius: GozShapes.radiusXL)
        .overlay(
            NoiseOverlay(opacity: 0.02)
                .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL))
        )
        .gozElevatedShadow()
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(GozColors.grayLight)
            TextField("Search countries or currencies...", text: $searchText)
                .font(.system(size: 14, design: .rounded))
                .foregroundColor(GozColors.dark)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(GozColors.grayLight)
                }
            }
        }
        .padding(12)
        .gozGlass(cornerRadius: GozShapes.radiusMedium)
        .gozCardShadow()
        .padding(.horizontal, 24)
    }
    
    private func regionIcon(for region: String) -> String {
        switch region {
        case "North America": return "globe.americas.fill"
        case "Europe": return "globe.europe.africa.fill"
        case "Middle East": return "globe.europe.africa.fill"
        case "Oceania": return "globe.asia.australia.fill"
        default: return "globe"
        }
    }
}

// MARK: - Country Row
struct CountryRow: View {
    let country: SendingCountry
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                FlagImage(country.code, size: 32)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(country.name)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    Text("\(country.currencyCode) \u{2022} \(country.currencySymbol)")
                        .font(.system(size: 12, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(GozColors.success)
                } else {
                    Circle()
                        .stroke(GozColors.border, lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .background(
                isSelected
                ? RoundedRectangle(cornerRadius: 0)
                    .fill(GozColors.primaryPurple.opacity(0.04))
                : nil
            )
        }
    }
}

// MARK: - Notifications Sheet
struct NotificationsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var transferUpdates = true
    @State private var rateAlerts = true
    @State private var promotions = false
    @State private var securityAlerts = true
    @State private var weeklyReport = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        VStack(spacing: 0) {
                            NotificationToggleRow(icon: "paperplane.fill", title: "Transfer Updates", subtitle: "Status changes for your transfers", color: GozColors.primaryPurple, isOn: $transferUpdates)
                            NotificationToggleRow(icon: "chart.line.uptrend.xyaxis", title: "Rate Alerts", subtitle: "When rates reach your target", color: GozColors.success, isOn: $rateAlerts)
                            NotificationToggleRow(icon: "shield.fill", title: "Security Alerts", subtitle: "Login attempts & password changes", color: GozColors.danger, isOn: $securityAlerts)
                            NotificationToggleRow(icon: "megaphone.fill", title: "Promotions", subtitle: "Special offers & discounts", color: GozColors.warning, isOn: $promotions)
                            NotificationToggleRow(icon: "doc.text.fill", title: "Weekly Report", subtitle: "Summary of your activity", color: GozColors.info, isOn: $weeklyReport)
                        }
                        .gozGlass(cornerRadius: GozShapes.radiusLarge)
                        .gozCardShadow()
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                    }
                }
            }
            .navigationTitle("Notifications")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

struct NotificationToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color.opacity(0.1))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(subtitle)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(GozColors.primaryPurple)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Payment Methods Sheet
struct PaymentMethodsSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Saved cards
                        VStack(alignment: .leading, spacing: 12) {
                            Text("SAVED CARDS")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 24)
                            
                            PaymentCardRow(brand: "Visa", last4: "4242", expiry: "12/27", isDefault: true)
                            PaymentCardRow(brand: "Mastercard", last4: "8888", expiry: "06/26", isDefault: false)
                        }
                        .padding(.top, 12)
                        
                        // Bank accounts
                        VStack(alignment: .leading, spacing: 12) {
                            Text("BANK ACCOUNTS")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 24)
                            
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(GozColors.info.opacity(0.1))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: "building.columns.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(GozColors.info)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Chase Checking")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(GozColors.dark)
                                    Text("****6789")
                                        .font(.system(size: 12, design: .rounded))
                                        .foregroundColor(GozColors.gray)
                                }
                                Spacer()
                                Text("Verified")
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundColor(GozColors.success)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Capsule().fill(GozColors.success.opacity(0.1)))
                            }
                            .padding(16)
                            .gozGlass(cornerRadius: GozShapes.radiusLarge)
                            .gozCardShadow()
                            .padding(.horizontal, 24)
                        }
                        
                        // Add new
                        Button { } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 18))
                                Text("Add Payment Method")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(GozColors.primaryPurple)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                    .strokeBorder(
                                        style: StrokeStyle(lineWidth: 1.5, dash: [8, 4])
                                    )
                                    .foregroundColor(GozColors.primaryPurple.opacity(0.3))
                            )
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Payment Methods")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

struct PaymentCardRow: View {
    let brand: String
    let last4: String
    let expiry: String
    let isDefault: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(brand == "Visa" ? GozColors.info.opacity(0.1) : GozColors.warning.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: "creditcard.fill")
                    .font(.system(size: 16))
                    .foregroundColor(brand == "Visa" ? GozColors.info : GozColors.warning)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(brand)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    if isDefault {
                        Text("Default")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(GozColors.primaryPurple)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(GozColors.primaryPurple.opacity(0.1)))
                    }
                }
                Text("**** \(last4) \u{2022} Exp \(expiry)")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(GozColors.grayLight)
        }
        .padding(16)
        .gozGlass(cornerRadius: GozShapes.radiusLarge)
        .gozCardShadow()
        .padding(.horizontal, 24)
    }
}

// MARK: - Transfer Limits Sheet
struct TransferLimitsSheet: View {
    let user: GozUser?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Current tier
                        VStack(spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Your Tier")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(GozColors.gray)
                                    Text(user?.kycStatus == .verified ? "Verified" : "Basic")
                                        .font(.system(size: 22, weight: .bold, design: .rounded))
                                        .foregroundColor(GozColors.dark)
                                }
                                Spacer()
                                ZStack {
                                    Circle()
                                        .fill(GozColors.primaryGradient)
                                        .frame(width: 48, height: 48)
                                    Image(systemName: user?.kycStatus == .verified ? "crown.fill" : "person.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(.white)
                                }
                            }
                        }
                        .padding(20)
                        .gozGlass(cornerRadius: GozShapes.radiusXL)
                        .gozElevatedShadow()
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        
                        // Limits
                        VStack(spacing: 0) {
                            LimitRow(label: "Per Transaction", value: "$3,000", used: "$0", progress: 0.0, color: GozColors.primaryPurple)
                            LimitRow(label: "Daily Limit", value: "$10,000", used: "$1,250", progress: 0.125, color: GozColors.info)
                            LimitRow(label: "Weekly Limit", value: "$25,000", used: "$4,750", progress: 0.19, color: GozColors.accentPurple)
                            LimitRow(label: "Monthly Limit", value: "$50,000", used: "$12,300", progress: 0.246, color: GozColors.success)
                        }
                        .gozGlass(cornerRadius: GozShapes.radiusLarge)
                        .gozCardShadow()
                        .padding(.horizontal, 24)
                        
                        // Upgrade notice
                        if user?.kycStatus != .verified {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(GozColors.primaryPurple)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Increase Your Limits")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(GozColors.dark)
                                    Text("Complete identity verification to unlock higher transfer limits.")
                                        .font(.system(size: 12, design: .rounded))
                                        .foregroundColor(GozColors.gray)
                                }
                            }
                            .padding(16)
                            .gozGlass(cornerRadius: GozShapes.radiusLarge)
                            .gozCardShadow()
                            .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Transfer Limits")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

struct LimitRow: View {
    let label: String
    let value: String
    let used: String
    let progress: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Spacer()
                Text(value)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.1))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: max(geo.size.width * progress, 0), height: 6)
                }
            }
            .frame(height: 6)
            
            HStack {
                Text("Used: \(used)")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
                Spacer()
                Text("Remaining: \(value)")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Change Password Sheet
struct ChangePasswordSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        VStack(spacing: 16) {
                            SecureProfileField(label: "Current Password", value: $currentPassword)
                            SecureProfileField(label: "New Password", value: $newPassword)
                            SecureProfileField(label: "Confirm New Password", value: $confirmPassword)
                            
                            VStack(alignment: .leading, spacing: 6) {
                                PasswordReqRow(text: "At least 8 characters", met: newPassword.count >= 8)
                                PasswordReqRow(text: "Contains uppercase letter", met: newPassword.range(of: "[A-Z]", options: .regularExpression) != nil)
                                PasswordReqRow(text: "Contains a number", met: newPassword.range(of: "[0-9]", options: .regularExpression) != nil)
                                PasswordReqRow(text: "Passwords match", met: !newPassword.isEmpty && newPassword == confirmPassword)
                            }
                            .padding(.top, 4)
                        }
                        .padding(20)
                        .gozGlass(cornerRadius: GozShapes.radiusXL)
                        .gozElevatedShadow()
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        
                        Button {
                            dismiss()
                        } label: {
                            Text("Update Password")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .fill(GozColors.primaryGradient)
                                )
                                .gozElevatedShadow()
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
            .navigationTitle("Change Password")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct SecureProfileField: View {
    let label: String
    @Binding var value: String
    @State private var showPassword = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(GozColors.gray)
            HStack {
                if showPassword {
                    TextField(label, text: $value)
                } else {
                    SecureField(label, text: $value)
                }
                Button { showPassword.toggle() } label: {
                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 13))
                        .foregroundColor(GozColors.grayLight)
                }
            }
            .font(.system(size: 14, design: .rounded))
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .stroke(GozColors.border, lineWidth: 0.5)
                    )
            )
        }
    }
}

struct PasswordReqRow: View {
    let text: String
    let met: Bool
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: met ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 12))
                .foregroundColor(met ? GozColors.success : GozColors.grayLight)
            Text(text)
                .font(.system(size: 12, design: .rounded))
                .foregroundColor(met ? GozColors.success : GozColors.grayLight)
        }
    }
}

// MARK: - Biometric Sheet
struct BiometricSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var biometricEnabled = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(GozColors.primaryPurple.opacity(0.1))
                            .frame(width: 120, height: 120)
                        Image(systemName: "faceid")
                            .font(.system(size: 52))
                            .foregroundColor(GozColors.primaryPurple)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Face ID Login")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(GozColors.dark)
                        Text("Use Face ID to quickly and securely sign in to your AirX account")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(GozColors.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    
                    Toggle(isOn: $biometricEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Enable Face ID")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(GozColors.dark)
                            Text(biometricEnabled ? "Active" : "Disabled")
                                .font(.system(size: 12, design: .rounded))
                                .foregroundColor(biometricEnabled ? GozColors.success : GozColors.grayLight)
                        }
                    }
                    .tint(GozColors.primaryPurple)
                    .padding(20)
                    .gozGlass(cornerRadius: GozShapes.radiusLarge)
                    .gozCardShadow()
                    .padding(.horizontal, 24)
                    
                    Spacer()
                    Spacer()
                }
            }
            .navigationTitle("Biometric Login")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Two Factor Sheet
struct TwoFactorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var twoFactorEnabled = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(GozColors.success.opacity(0.1))
                                    .frame(width: 52, height: 52)
                                Image(systemName: "lock.shield.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(GozColors.success)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Two-Factor Authentication")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundColor(GozColors.dark)
                                Text(twoFactorEnabled ? "Your account has extra protection" : "Recommended for account security")
                                    .font(.system(size: 12, design: .rounded))
                                    .foregroundColor(GozColors.gray)
                            }
                            Spacer()
                        }
                        .padding(20)
                        .gozGlass(cornerRadius: GozShapes.radiusXL)
                        .gozElevatedShadow()
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("VERIFICATION METHOD")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 0) {
                                TwoFactorMethodRow(icon: "message.fill", title: "SMS Code", subtitle: "Receive code via text message", selected: true)
                                TwoFactorMethodRow(icon: "envelope.fill", title: "Email Code", subtitle: "Receive code via email", selected: false)
                                TwoFactorMethodRow(icon: "key.fill", title: "Authenticator App", subtitle: "Google Authenticator, Authy", selected: false)
                            }
                            .gozGlass(cornerRadius: GozShapes.radiusLarge)
                            .gozCardShadow()
                            .padding(.horizontal, 24)
                        }
                        
                        Toggle(isOn: $twoFactorEnabled) {
                            Text("Enable 2FA")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundColor(GozColors.dark)
                        }
                        .tint(GozColors.primaryPurple)
                        .padding(16)
                        .gozGlass(cornerRadius: GozShapes.radiusLarge)
                        .gozCardShadow()
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Two-Factor Auth")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

struct TwoFactorMethodRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let selected: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(GozColors.primaryPurple.opacity(0.1))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(GozColors.primaryPurple)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(subtitle)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
            }
            Spacer()
            Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 20))
                .foregroundColor(selected ? GozColors.primaryPurple : GozColors.border)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Active Sessions Sheet
struct ActiveSessionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("CURRENT SESSION")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 24)
                            
                            SessionRow(device: "iPhone 16 Pro", location: "Washington, DC", time: "Active now", isCurrent: true)
                        }
                        .padding(.top, 12)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("OTHER SESSIONS")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 24)
                            
                            SessionRow(device: "MacBook Pro", location: "Washington, DC", time: "2 hours ago", isCurrent: false)
                        }
                        
                        Button { } label: {
                            HStack {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 15))
                                Text("Sign Out All Other Sessions")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                            }
                            .foregroundColor(GozColors.danger)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                    .fill(GozColors.danger.opacity(0.06))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                            .stroke(GozColors.danger.opacity(0.2), lineWidth: 1)
                                    )
                            )
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Active Sessions")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

struct SessionRow: View {
    let device: String
    let location: String
    let time: String
    let isCurrent: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isCurrent ? GozColors.success.opacity(0.1) : GozColors.primaryPurple.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: device.contains("iPhone") ? "iphone" : "laptopcomputer")
                    .font(.system(size: 18))
                    .foregroundColor(isCurrent ? GozColors.success : GozColors.primaryPurple)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(device)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    if isCurrent {
                        Text("This device")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(GozColors.success)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(GozColors.success.opacity(0.1)))
                    }
                }
                Text("\(location) \u{2022} \(time)")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            Spacer()
        }
        .padding(16)
        .gozGlass(cornerRadius: GozShapes.radiusLarge)
        .gozCardShadow()
        .padding(.horizontal, 24)
    }
}

// MARK: - Help Center Sheet
struct HelpCenterSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let faqs: [(q: String, a: String)] = [
        ("How long do transfers take?", "Most transfers arrive within 5-30 minutes during bank working hours. Transfers initiated outside banking hours may take up to 24 hours."),
        ("What are the fees?", "AirX charges a flat fee starting at $2.99 per transfer. The exact fee depends on the amount and payment method."),
        ("Is my money safe?", "Yes. AirX is FinCEN registered, AML/KYC compliant, and uses bank-level encryption. Your funds are protected at every step."),
        ("How do I verify my identity?", "Go to Profile > Identity Verification and follow the steps to upload your ID document and take a selfie. Verification typically takes 1-2 business days."),
        ("Can I cancel a transfer?", "Transfers can be cancelled within 30 minutes of initiation if they haven't been processed yet. Contact support for assistance.")
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        HStack(spacing: 12) {
                            HelpContactCard(icon: "bubble.left.fill", title: "Chat", color: GozColors.primaryPurple)
                            HelpContactCard(icon: "envelope.fill", title: "Email", color: GozColors.info)
                            HelpContactCard(icon: "phone.fill", title: "Call", color: GozColors.success)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 12)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("FREQUENTLY ASKED QUESTIONS")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 24)
                            
                            VStack(spacing: 0) {
                                ForEach(faqs.indices, id: \.self) { index in
                                    FAQRow(question: faqs[index].q, answer: faqs[index].a)
                                }
                            }
                            .gozGlass(cornerRadius: GozShapes.radiusLarge)
                            .gozCardShadow()
                            .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Help Center")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

struct HelpContactCard: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 17))
                    .foregroundColor(color)
            }
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(GozColors.dark)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .gozTintedGlass(tint: color, cornerRadius: GozShapes.radiusLarge)
        .gozCardShadow()
    }
}

struct FAQRow: View {
    let question: String
    let answer: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Text(question)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.dark)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(GozColors.grayLight)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            
            if isExpanded {
                Text(answer)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundColor(GozColors.gray)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Refer a Friend Sheet
struct ReferFriendSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(GozColors.primaryPurple.opacity(0.1))
                            .frame(width: 100, height: 100)
                        Circle()
                            .fill(GozColors.primaryGradient)
                            .frame(width: 80, height: 80)
                            .shadow(color: GozColors.primaryPurple.opacity(0.3), radius: 15, y: 6)
                        Image(systemName: "gift.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Earn $10 Per Referral")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(GozColors.dark)
                        Text("Share your code with friends. When they complete their first transfer, you both get $10!")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(GozColors.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    VStack(spacing: 8) {
                        Text("YOUR REFERRAL CODE")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(2)
                            .foregroundColor(GozColors.gray)
                        
                        Text("AIRX-AK2024")
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(GozColors.primaryPurple)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .gozGlass(cornerRadius: GozShapes.radiusMedium)
                    }
                    .padding(20)
                    .gozGlass(cornerRadius: GozShapes.radiusXL)
                    .gozElevatedShadow()
                    .padding(.horizontal, 24)
                    
                    Button { } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 15, weight: .semibold))
                            Text("Share Invite Link")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .fill(GozColors.primaryGradient)
                        )
                        .gozElevatedShadow()
                    }
                    .padding(.horizontal, 24)
                    .gozShimmer()
                    
                    HStack(spacing: 24) {
                        VStack(spacing: 2) {
                            Text("3")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(GozColors.dark)
                            Text("Invited")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundColor(GozColors.grayLight)
                        }
                        
                        Rectangle()
                            .fill(GozColors.border)
                            .frame(width: 1, height: 30)
                        
                        VStack(spacing: 2) {
                            Text("2")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(GozColors.dark)
                            Text("Joined")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundColor(GozColors.grayLight)
                        }
                        
                        Rectangle()
                            .fill(GozColors.border)
                            .frame(width: 1, height: 30)
                        
                        VStack(spacing: 2) {
                            Text("$20")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(GozColors.success)
                            Text("Earned")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundColor(GozColors.grayLight)
                        }
                    }
                    
                    Spacer()
                    Spacer()
                }
            }
            .navigationTitle("Refer a Friend")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    ProfileView(user: AppStateManager.demoUser, onSignOut: {})
        .environment(LocalizationManager())
        .environment(AppStateManager())
}
