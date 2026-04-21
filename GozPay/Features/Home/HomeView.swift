//
//  HomeView.swift
//  GozPay
//
//  Premium light home dashboard with soft gradients and elegant cards
//

import SwiftUI

struct HomeView: View {
    @Environment(AppStateManager.self) private var appState
    @State private var showNotifications = false
    @State private var showSendMoney = false
    @State private var showKYC = false
    @State private var animateCards = false
    @State private var ratesService = RatesService.shared
    @State private var orbPhase: CGFloat = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var isLoading = true
    @State private var showRecipients = false
    
    let user: GozUser?
    var onSwitchTab: ((TabItem) -> Void)?
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Light background
                LinearGradient(
                    colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                // Soft animated orbs
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.08))
                    .frame(width: 300, height: 300)
                    .blur(radius: 100)
                    .offset(x: -60, y: -350 + orbPhase * 0.5)
                
                Circle()
                    .fill(GozColors.electricBlue.opacity(0.06))
                    .frame(width: 250, height: 250)
                    .blur(radius: 80)
                    .offset(x: 120, y: -180 - orbPhase * 0.3)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Header
                        headerSection
                        
                        if isLoading {
                            // Skeleton loading state
                            SkeletonHeroCard()
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                ForEach(0..<4, id: \.self) { _ in
                                    VStack(spacing: 10) {
                                        SkeletonShape(width: 56, height: 56, cornerRadius: GozShapes.radiusMedium)
                                        SkeletonShape(width: 40, height: 10)
                                    }
                                }
                            }
                            .padding(.horizontal, 24)
                            
                            VStack(spacing: 0) {
                                ForEach(0..<3, id: \.self) { _ in
                                    SkeletonTransactionRow()
                                }
                            }
                            .padding(.horizontal, 24)
                        } else {
                            // Hero card
                            heroRateCard
                            
                            // Quick Actions
                            quickActionsGrid
                            
                            // KYC Banner
                            if user?.kycStatus != .verified {
                                Button { showKYC = true } label: {
                                    kycBanner
                                }
                            }
                            
                            // Recent Transactions
                            recentTransactionsSection
                            
                            // Promo banner
                            promoBanner
                        }
                    }
                    .padding(.bottom, 100)
                }
                .hideNavigationBar()
                .refreshable {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    #endif
                    await ratesService.fetchRates(baseCurrency: appState.selectedCurrencyCode)
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                    orbPhase = 40
                }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
                    animateCards = true
                }
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    pulseScale = 1.15
                }
            }
            .sheet(isPresented: $showSendMoney) {
                SendMoneyView()
            }
            .sheet(isPresented: $showKYC) {
                KYCVerificationView()
            }
            .sheet(isPresented: $showRecipients) {
                NavigationStack {
                    RecipientsView()
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button { showRecipients = false } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(GozColors.grayLight)
                                }
                            }
                        }
                }
            }
            .task {
                await ratesService.fetchRates(baseCurrency: appState.selectedCurrencyCode)
                withAnimation(.easeOut(duration: 0.3)) {
                    isLoading = false
                }
            }
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(L10n.welcomeBack.uppercased())
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .tracking(2)
                    .foregroundColor(GozColors.gray)
                Text(user?.firstName ?? "User")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
            }
            
            Spacer()
            
            // Notification bell
            Button {
                showNotifications = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 48, height: 48)
                        .shadow(color: GozColors.primaryPurple.opacity(0.1), radius: 10, y: 4)
                    
                    Image(systemName: "bell.fill")
                        .font(.system(size: 18))
                        .foregroundColor(GozColors.dark.opacity(0.7))
                        .frame(width: 48, height: 48)
                    
                    Circle()
                        .fill(GozColors.danger)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        .offset(x: -8, y: 8)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }
    
    // MARK: - Hero Rate Card
    private var heroRateCard: some View {
        ZStack {
            // Card background
            RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                .fill(GozColors.primaryGradient)
            
            // Decorative layers
            RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.15), Color.white.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
            
            // Noise texture
            NoiseOverlay(opacity: 0.04)
                .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL))
            
            // Floating circles
            Circle()
                .fill(Color.white.opacity(0.06))
                .frame(width: 200, height: 200)
                .offset(x: 110, y: -50)
            
            Circle()
                .fill(Color.white.opacity(0.04))
                .frame(width: 140, height: 140)
                .offset(x: -90, y: 70)
            
            VStack(spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(L10n.bestRateToday.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.5))
                        
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("1 \(appState.selectedCurrencyCode)")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.4))
                            Text(String(format: "%.2f ETB", ratesService.getBestRate()?.sellRate ?? 130.25))
                                .font(.system(size: 26, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                    }
                    
                    Spacer()
                    
                    // Live badge with pulse
                    HStack(spacing: 6) {
                        Circle()
                            .fill(GozColors.success)
                            .frame(width: 6, height: 6)
                            .scaleEffect(pulseScale)
                        Text(L10n.live)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(1)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .opacity(0.8)
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.2), lineWidth: 0.5)
                    )
                }
                
                // Send button
                Button {
                    showSendMoney = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 14, weight: .semibold))
                        Text(L10n.sendMoneyNow)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .tracking(0.3)
                    }
                    .foregroundColor(GozColors.primaryPurple)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .fill(.white)
                    )
                }
            }
            .padding(24)
        }
        .frame(height: 200)
        .padding(.horizontal, 24)
        .offset(y: animateCards ? 0 : 30)
        .opacity(animateCards ? 1 : 0)
    }
    
    // MARK: - Quick Actions
    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L10n.quickActions.uppercased())
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2)
                .foregroundColor(GozColors.gray)
                .padding(.horizontal, 24)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                LightQuickAction(icon: "paperplane.fill", label: "Send", color: GozColors.primaryPurple) {
                    showSendMoney = true
                }
                LightQuickAction(icon: "chart.bar.fill", label: "Rates", color: GozColors.electricBlue) {
                    onSwitchTab?(.rates)
                }
                LightQuickAction(icon: "person.2.fill", label: "Recipients", color: GozColors.accentPurple) {
                    showRecipients = true
                }
                LightQuickAction(icon: "clock.fill", label: "History", color: GozColors.success) {
                    onSwitchTab?(.history)
                }
            }
            .padding(.horizontal, 24)
        }
        .offset(y: animateCards ? 0 : 20)
        .opacity(animateCards ? 1 : 0)
    }
    
    // MARK: - KYC Banner
    private var kycBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(GozColors.warning.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(GozColors.warning)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.completeVerification)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text(L10n.verifyIdentity)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(GozColors.grayLight)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                .fill(Color.white)
                .shadow(color: GozColors.warning.opacity(0.1), radius: 10, y: 4)
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                        .stroke(GozColors.warning.opacity(0.2), lineWidth: 0.8)
                )
        )
        .padding(.horizontal, 24)
    }
    
    // MARK: - Recent Transactions
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(L10n.recentTransfers.uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(2)
                    .foregroundColor(GozColors.gray)
                Spacer()
                Button(L10n.seeAll) { onSwitchTab?(.history) }
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.primaryPurple)
            }
            .padding(.horizontal, 24)
            
            VStack(spacing: 0) {
                LightTransactionRow(
                    name: "Abeba Mekonnen", bank: "CBE",
                    amount: "$250.00", etbAmount: "32,562.50 ETB",
                    status: .completed, date: "Mar 25"
                )
                Rectangle().fill(GozColors.border.opacity(0.5)).frame(height: 0.5).padding(.horizontal, 16)
                LightTransactionRow(
                    name: "Yohannes Tadesse", bank: "Awash",
                    amount: "$500.00", etbAmount: "65,100.00 ETB",
                    status: .processing, date: "Mar 24"
                )
                Rectangle().fill(GozColors.border.opacity(0.5)).frame(height: 0.5).padding(.horizontal, 16)
                LightTransactionRow(
                    name: "Sara Bekele", bank: "Dashen",
                    amount: "$150.00", etbAmount: "19,492.50 ETB",
                    status: .completed, date: "Mar 22"
                )
            }
            .padding(.vertical, 4)
            .gozPremiumCard()
            .padding(.horizontal, 24)
        }
    }
    
    // MARK: - Promo Banner
    private var promoBanner: some View {
        ZStack {
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                .fill(GozColors.accentGradient)
            
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.15), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L10n.referEarn)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text(L10n.referralPromo)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "gift.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.white.opacity(0.2))
            }
            .padding(20)
        }
        .frame(height: 100)
        .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusLarge))
        .gozShimmer()
        .padding(.horizontal, 24)
    }
}

// MARK: - Light Quick Action Button
struct LightQuickAction: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button {
            #if canImport(UIKit)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            #endif
            action()
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(Color.white)
                        .frame(width: 56, height: 56)
                        .shadow(color: color.opacity(0.15), radius: 10, y: 4)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - Light Transaction Row
struct LightTransactionRow: View {
    let name: String
    let bank: String
    let amount: String
    let etbAmount: String
    let status: TransactionStatus
    let date: String
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.1))
                    .frame(width: 44, height: 44)
                Text(String(name.prefix(1)))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.primaryPurple)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text("\(bank) \u{2022} \(date)")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(amount)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                HStack(spacing: 4) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 6, height: 6)
                    Text(status.displayName)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundColor(statusColor)
                }
            }
        }
        .padding(16)
    }
    
    private var statusColor: Color {
        switch status {
        case .completed: return GozColors.success
        case .processing: return GozColors.warning
        case .failed: return GozColors.danger
        case .cancelled: return GozColors.gray
        default: return GozColors.info
        }
    }
}

#Preview {
    HomeView(user: AppStateManager.demoUser, onSwitchTab: { _ in })
        .environment(AppStateManager())
}
