//
//  MainTabView.swift
//  GozPay
//
//  Premium light floating tab bar with animated indicators
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    @State private var showSendMoney = false
    @State private var sendButtonScale: CGFloat = 1.0
    
    let user: GozUser?
    var onSignOut: () -> Void
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            Group {
                switch selectedTab {
                case .home:
                    HomeView(user: user) { tab in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = tab
                        }
                    }
                case .rates:
                    ExchangeRatesView()
                case .send:
                    EmptyView()
                case .history:
                    TransactionHistoryView()
                case .profile:
                    ProfileView(user: user, onSignOut: onSignOut) { tab in
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = tab
                        }
                    }
                }
            }
            
            // Floating light tab bar
            floatingTabBar
        }
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $showSendMoney) {
            SendMoneyView()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                sendButtonScale = 1.08
            }
        }
    }
    
    // MARK: - Floating Tab Bar
    private var floatingTabBar: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases, id: \.self) { tab in
                if tab == .send {
                    // Center send button
                    Button {
                        #if canImport(UIKit)
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        #endif
                        showSendMoney = true
                    } label: {
                        ZStack {
                            // Outer glow
                            Circle()
                                .fill(GozColors.primaryPurple.opacity(0.2))
                                .frame(width: 66, height: 66)
                                .blur(radius: 8)
                                .scaleEffect(sendButtonScale)
                            
                            Circle()
                                .fill(GozColors.primaryGradient)
                                .frame(width: 56, height: 56)
                                .shadow(color: GozColors.primaryPurple.opacity(0.3), radius: 12, y: 4)
                            
                            // Glossy shine
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.25), Color.clear],
                                        startPoint: .top,
                                        endPoint: .center
                                    )
                                )
                                .frame(width: 56, height: 56)
                            
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .gozShimmer()
                        .offset(y: -20)
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    Button {
                        #if canImport(UIKit)
                        UISelectionFeedbackGenerator().selectionChanged()
                        #endif
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedTab = tab
                        }
                    } label: {
                        VStack(spacing: 4) {
                            ZStack {
                                Image(systemName: selectedTab == tab ? tab.selectedIcon : tab.icon)
                                    .font(.system(size: 20))
                                    .foregroundColor(selectedTab == tab ? GozColors.primaryPurple : GozColors.grayLight)
                                    .scaleEffect(selectedTab == tab ? 1.1 : 1.0)
                            }
                            
                            Text(tab.label)
                                .font(.system(size: 10, weight: selectedTab == tab ? .semibold : .regular, design: .rounded))
                                .foregroundColor(selectedTab == tab ? GozColors.primaryPurple : GozColors.grayLight)
                            
                            // Active indicator dot
                            Circle()
                                .fill(selectedTab == tab ? GozColors.primaryPurple : Color.clear)
                                .frame(width: 4, height: 4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 20)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: GozShapes.radiusXXL)
                    .fill(.ultraThinMaterial)
                
                RoundedRectangle(cornerRadius: GozShapes.radiusXXL)
                    .fill(Color.white.opacity(0.6))
                
                RoundedRectangle(cornerRadius: GozShapes.radiusXXL)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.5), GozColors.primaryPurple.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.5
                    )
            }
            .shadow(color: GozColors.primaryPurple.opacity(0.1), radius: 24, y: -6)
            .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - Tab Items
enum TabItem: CaseIterable {
    case home, rates, send, history, profile
    
    var icon: String {
        switch self {
        case .home: return "house"
        case .rates: return "chart.line.uptrend.xyaxis"
        case .send: return "paperplane"
        case .history: return "clock"
        case .profile: return "person"
        }
    }
    
    var selectedIcon: String {
        switch self {
        case .home: return "house.fill"
        case .rates: return "chart.line.uptrend.xyaxis"
        case .send: return "paperplane.fill"
        case .history: return "clock.fill"
        case .profile: return "person.fill"
        }
    }
    
    var label: String {
        switch self {
        case .home: return "Home"
        case .rates: return "Rates"
        case .send: return "Send"
        case .history: return "History"
        case .profile: return "Profile"
        }
    }
}

#Preview {
    MainTabView(user: AppStateManager.demoUser, onSignOut: {})
}
