//
//  ExchangeRatesView.swift
//  GozPay
//
//  Premium light exchange rate comparison with elegant bank cards
//

import SwiftUI

struct ExchangeRatesView: View {
    @State private var ratesService = RatesService.shared
    @State private var sortOrder: SortOrder = .bestRate
    @State private var selectedCurrency: String = "USD"
    @State private var amount: String = "100"
    @State private var showCurrencyPicker = false
    @State private var pulseScale: CGFloat = 1.0
    @State private var autoRefreshTimer: Timer?
    
    enum SortOrder: String, CaseIterable {
        case bestRate = "Best Rate"
        case bankName = "A-Z"
    }
    
    private var sortedBanks: [EthiopianBank] {
        switch sortOrder {
        case .bestRate:
            return ratesService.rates.sorted { $0.sellRate > $1.sellRate }
        case .bankName:
            return ratesService.rates.sorted { $0.name < $1.name }
        }
    }
    
    private var amountValue: Double {
        Double(amount) ?? 100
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
                
                // Soft orbs
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.08))
                    .frame(width: 300, height: 300)
                    .blur(radius: 100)
                    .offset(x: -50, y: -300)
                
                Circle()
                    .fill(GozColors.electricBlue.opacity(0.06))
                    .frame(width: 200, height: 200)
                    .blur(radius: 70)
                    .offset(x: 100, y: -150)
                
                VStack(spacing: 0) {
                    amountHeader
                    sortBar
                    
                    // Bank rates list
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            ForEach(Array(sortedBanks.enumerated()), id: \.element.id) { index, bank in
                                LightBankRateCard(
                                    bank: bank,
                                    sendAmount: amountValue,
                                    rank: index + 1,
                                    isBestRate: index == 0 && sortOrder == .bestRate
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .padding(.bottom, 120)
                    }
                    .refreshable {
                        await refreshRates()
                    }
                }
            }
            .navigationTitle("Exchange Rates")
            .inlineNavigationBar()
            .task {
                await ratesService.fetchRates(baseCurrency: selectedCurrency)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.2
                }
                // Auto-refresh every 60 seconds
                autoRefreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
                    Task {
                        await ratesService.fetchRates(baseCurrency: selectedCurrency, forceRefresh: true)
                    }
                }
            }
            .onDisappear {
                autoRefreshTimer?.invalidate()
                autoRefreshTimer = nil
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task { await refreshRates() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(GozColors.primaryPurple)
                            .rotationEffect(.degrees(ratesService.isLoading ? 360 : 0))
                            .animation(ratesService.isLoading ? .linear(duration: 1).repeatForever(autoreverses: false) : .default, value: ratesService.isLoading)
                    }
                }
            }
        }
    }
    
    // MARK: - Amount Header
    private var amountHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                    .fill(GozColors.primaryGradient)
                
                // Glossy overlay
                RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.15), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                
                // Noise texture
                NoiseOverlay(opacity: 0.04)
                    .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL))
                
                VStack(spacing: 14) {
                    Text("YOU SEND")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.85))
                    
                    HStack(spacing: 8) {
                        Text("$")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        TextField("100", text: $amount)
                            .font(.system(size: 42, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            #if !os(macOS)
                            .keyboardType(.decimalPad)
                            #endif
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 200)
                            .tint(.white)
                    }
                    
                    // Currency selector
                    Button {
                        showCurrencyPicker = true
                    } label: {
                        HStack(spacing: 6) {
                            FlagImage("US", size: 22)
                            Text(selectedCurrency)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.white)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.15)))
                    }
                    
                    // Last updated + data source
                    HStack(spacing: 6) {
                        Circle()
                            .fill(ratesService.dataSource == .live ? GozColors.success : Color.orange)
                            .frame(width: 6, height: 6)
                            .scaleEffect(pulseScale)
                        Text("\(ratesService.dataSource.rawValue) rates \u{2022} Updated \(timeAgo(ratesService.lastUpdated))")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .opacity(0.5)
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                    )
                }
                .padding(.vertical, 24)
            }
            .frame(height: 210)
            .padding(.horizontal, 24)
        }
        .padding(.top, 8)
    }
    
    // MARK: - Sort Bar
    private var sortBar: some View {
        HStack {
            Text("\(ratesService.rates.count) Banks")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(GozColors.gray)
            
            Spacer()
            
            HStack(spacing: 8) {
                ForEach(SortOrder.allCases, id: \.self) { order in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            sortOrder = order
                        }
                    } label: {
                        Text(order.rawValue)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(sortOrder == order ? .white : GozColors.gray)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill(sortOrder == order ? GozColors.primaryPurple : Color.white)
                                    .shadow(color: sortOrder == order ? Color.clear : GozColors.primaryPurple.opacity(0.06), radius: 4, y: 2)
                            )
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }
    
    private func refreshRates() async {
        await ratesService.fetchRates(baseCurrency: selectedCurrency, forceRefresh: true)
    }
    
    private func timeAgo(_ date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))
        if seconds < 60 { return "just now" }
        if seconds < 3600 { return "\(seconds / 60)m ago" }
        return "\(seconds / 3600)h ago"
    }
}

// MARK: - Light Bank Rate Card
struct LightBankRateCard: View {
    let bank: EthiopianBank
    let sendAmount: Double
    let rank: Int
    let isBestRate: Bool
    
    private var receiveAmount: Double {
        sendAmount * bank.sellRate
    }
    
    var body: some View {
        VStack(spacing: 0) {
            if isBestRate {
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 10))
                        Text("BEST RATE")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(1)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "F59E0B"), Color(hex: "FBBF24")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(color: Color(hex: "F59E0B").opacity(0.3), radius: 6, y: 2)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 4)
            }
            
            HStack(spacing: 14) {
                Image(bank.logoName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 42, height: 42)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isBestRate ? GozColors.success.opacity(0.3) : GozColors.border.opacity(0.3), lineWidth: 0.5)
                    )
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(bank.shortName)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    Text("1 USD = \(String(format: "%.2f", bank.sellRate)) ETB")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 3) {
                    Text("\(formatCurrency(receiveAmount)) ETB")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(isBestRate ? GozColors.success : GozColors.dark)
                    Text("Recipient gets")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.grayLight)
                }
            }
            .padding(16)
        }
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                .fill(Color.white)
                .overlay(
                    isBestRate
                    ? RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "FFFBEB").opacity(0.5), Color(hex: "FEF3C7").opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    : nil
                )
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                        .stroke(
                            isBestRate
                            ? LinearGradient(
                                colors: [Color(hex: "F59E0B").opacity(0.4), Color(hex: "FBBF24").opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                              )
                            : LinearGradient(
                                colors: [GozColors.border.opacity(0.5), GozColors.border.opacity(0.5)],
                                startPoint: .leading,
                                endPoint: .trailing
                              ),
                            lineWidth: isBestRate ? 1.5 : 0.5
                        )
                )
                .shadow(color: isBestRate ? Color(hex: "F59E0B").opacity(0.15) : GozColors.primaryPurple.opacity(0.06), radius: isBestRate ? 16 : 10, y: isBestRate ? 6 : 4)
        )
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "0.00"
    }
}

#Preview {
    ExchangeRatesView()
}
