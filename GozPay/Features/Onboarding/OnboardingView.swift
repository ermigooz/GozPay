//
//  OnboardingView.swift
//  GozPay
//
//  Premium light onboarding with colorful illustrations and elegant transitions
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    var onComplete: () -> Void
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Send Money\nBack Home",
            subtitle: "Transfer money to Ethiopia from anywhere in the world. Fast, secure, and at the best exchange rates.",
            iconName: "globe.americas.fill",
            gradientColors: [Color(hex: "7C3AED"), Color(hex: "4F46E5")]
        ),
        OnboardingPage(
            title: "Best Exchange\nRates Live",
            subtitle: "Compare real-time exchange rates from all major Ethiopian banks. Choose the best rate for your transfer.",
            iconName: "chart.line.uptrend.xyaxis",
            gradientColors: [Color(hex: "6366F1"), Color(hex: "8B5CF6")]
        ),
        OnboardingPage(
            title: "Safe & Fully\nCompliant",
            subtitle: "Licensed and regulated. Your transfers are protected with bank-level security and full regulatory compliance.",
            iconName: "shield.checkered",
            gradientColors: [Color(hex: "059669"), Color(hex: "10B981")]
        ),
        OnboardingPage(
            title: "Instant\nDelivery",
            subtitle: "Recipients receive funds directly to their bank accounts within minutes. Track every transfer in real-time.",
            iconName: "bolt.fill",
            gradientColors: [Color(hex: "F59E0B"), Color(hex: "D97706")]
        )
    ]
    
    var body: some View {
        ZStack {
            // Light background with soft gradient
            backgroundLayer
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button {
                        onComplete()
                    } label: {
                        Text("Skip")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(GozColors.gray)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(GozColors.white)
                                    .shadow(color: GozColors.primaryPurple.opacity(0.1), radius: 8, y: 2)
                            )
                    }
                    .padding(.trailing, 24)
                    .padding(.top, 12)
                }
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                        OnboardingPageView(page: page, isAnimating: currentPage == index)
                            .tag(index)
                    }
                }
                #if !os(macOS)
                .tabViewStyle(.page(indexDisplayMode: .never))
                #endif
                .animation(.easeInOut(duration: 0.4), value: currentPage)
                
                // Bottom section
                VStack(spacing: 28) {
                    // Page indicator
                    HStack(spacing: 10) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            ZStack {
                                if index == currentPage {
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: pages[currentPage].gradientColors,
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .frame(width: 36, height: 6)
                                        .shadow(color: pages[currentPage].gradientColors.first?.opacity(0.4) ?? .clear, radius: 6, y: 2)
                                } else {
                                    Capsule()
                                        .fill(GozColors.border)
                                        .frame(width: 6, height: 6)
                                }
                            }
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                        }
                    }
                    
                    // Action button
                    if currentPage < pages.count - 1 {
                        GozPrimaryButton(title: "Continue", icon: "arrow.right") {
                            withAnimation { currentPage += 1 }
                        }
                        .padding(.horizontal, 28)
                    } else {
                        GozPrimaryButton(title: "Get Started", icon: "sparkles") {
                            onComplete()
                        }
                        .gozShimmer()
                        .padding(.horizontal, 28)
                    }
                }
                .padding(.bottom, 50)
            }
        }
    }
    
    // MARK: - Background
    private var backgroundLayer: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Soft colored orbs that shift with page
            Circle()
                .fill(pages[currentPage].gradientColors.first ?? GozColors.primaryPurple)
                .frame(width: 300, height: 300)
                .blur(radius: 120)
                .offset(x: -60, y: -200)
                .opacity(0.12)
                .animation(.easeInOut(duration: 0.8), value: currentPage)
            
            Circle()
                .fill(pages[currentPage].gradientColors.last ?? GozColors.accentPurple)
                .frame(width: 250, height: 250)
                .blur(radius: 100)
                .offset(x: 80, y: 100)
                .opacity(0.08)
                .animation(.easeInOut(duration: 0.8), value: currentPage)
        }
    }
}

// MARK: - Onboarding Page
struct OnboardingPageView: View {
    let page: OnboardingPage
    let isAnimating: Bool
    
    @State private var iconScale: CGFloat = 0.5
    @State private var iconOpacity: Double = 0
    @State private var textOpacity: Double = 0
    @State private var textOffset: CGFloat = 24
    @State private var decorRotation: Double = 0
    @State private var orbitRotation: Double = 0
    
    var body: some View {
        VStack(spacing: 36) {
            Spacer()
            
            // Illustration
            ZStack {
                // Rotating orbit track
                Circle()
                    .strokeBorder(
                        AngularGradient(
                            colors: [
                                page.gradientColors.first?.opacity(0) ?? .clear,
                                page.gradientColors.first?.opacity(0.2) ?? .clear,
                                page.gradientColors.last?.opacity(0.35) ?? .clear,
                                page.gradientColors.first?.opacity(0.2) ?? .clear,
                                page.gradientColors.first?.opacity(0) ?? .clear,
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 1.2)
                    )
                    .frame(width: 260, height: 260)
                    .rotationEffect(.degrees(decorRotation))
                
                // Orbiting dot
                Circle()
                    .fill(page.gradientColors.last ?? .white)
                    .frame(width: 8, height: 8)
                    .shadow(color: page.gradientColors.last?.opacity(0.6) ?? .clear, radius: 6)
                    .offset(y: -130)
                    .rotationEffect(.degrees(orbitRotation))
                
                // Glow backdrop with noise texture
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    page.gradientColors.first?.opacity(0.12) ?? .clear,
                                    page.gradientColors.last?.opacity(0.04) ?? .clear,
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 30,
                                endRadius: 120
                            )
                        )
                        .frame(width: 240, height: 240)
                    
                    NoiseOverlay(opacity: 0.04)
                        .frame(width: 240, height: 240)
                        .clipShape(Circle())
                }
                
                // Icon container - white card with colored shadow
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: 130, height: 130)
                        .shadow(color: page.gradientColors.first?.opacity(0.2) ?? .clear, radius: 24, y: 8)
                    
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [page.gradientColors.first?.opacity(0.15) ?? .clear, Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                        .frame(width: 130, height: 130)
                    
                    Image(systemName: page.iconName)
                        .font(.system(size: 50, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: page.gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: page.gradientColors.first?.opacity(0.3) ?? .clear, radius: 10, y: 5)
                }
                .scaleEffect(iconScale)
                .opacity(iconOpacity)
                
                // Orbiting smaller elements
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(page.gradientColors[i % page.gradientColors.count].opacity(0.4))
                        .frame(width: CGFloat(6 + i * 3), height: CGFloat(6 + i * 3))
                        .blur(radius: 1)
                        .offset(
                            x: CGFloat([-90, 100, -70][i]),
                            y: CGFloat([-40, 30, 70][i])
                        )
                        .opacity(iconOpacity * 0.6)
                }
            }
            .frame(height: 300)
            
            // Text content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                
                Text(page.subtitle)
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.horizontal, 36)
            }
            .opacity(textOpacity)
            .offset(y: textOffset)
            
            Spacer()
            Spacer()
        }
        .onChange(of: isAnimating) { _, newValue in
            if newValue { resetAndAnimate() }
        }
        .onAppear {
            if isAnimating { resetAndAnimate() }
        }
    }
    
    private func resetAndAnimate() {
        iconScale = 0.5; iconOpacity = 0; textOpacity = 0; textOffset = 24
        decorRotation = 0; orbitRotation = 0
        
        withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1)) {
            iconScale = 1.0; iconOpacity = 1.0
        }
        withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.25)) {
            textOpacity = 1.0; textOffset = 0
        }
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false).delay(0.2)) {
            decorRotation = 360
        }
        withAnimation(.linear(duration: 6).repeatForever(autoreverses: false).delay(0.2)) {
            orbitRotation = 360
        }
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
