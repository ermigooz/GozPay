//
//  SendMoneyView.swift
//  GozPay
//
//  Premium light multi-step send money flow with elegant cards
//

import SwiftUI

struct SendMoneyView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppStateManager.self) private var appState
    @State private var currentStep = 0
    @State private var sendAmount = ""
    @State private var selectedBank: EthiopianBank?
    @State private var recipientName = ""
    @State private var recipientAccount = ""
    @State private var recipientPhone = ""
    @State private var selectedPurpose: TransferPurpose?
    @State private var isProcessing = false
    @State private var isComplete = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var transferReference = ""
    @State private var estimate: TransferEstimateResponse?
    @State private var successScale: CGFloat = 0.3
    @State private var successCheckOpacity: Double = 0
    @State private var showReceipt = false
    
    @State private var ratesService = RatesService.shared
    private let transferService = TransferService.shared
    private let paymentService = PaymentService.shared
    
    private var banks: [EthiopianBank] { ratesService.rates }
    
    private let totalSteps = 4
    
    private var fee: Double {
        estimate?.fee ?? 4.99
    }
    
    private var sendAmountValue: Double {
        Double(sendAmount) ?? 0
    }
    
    private var receiveAmount: Double {
        estimate?.receiveAmount ?? (sendAmountValue * (selectedBank?.sellRate ?? 130.0))
    }
    
    private var totalCost: Double {
        estimate?.totalCost ?? (sendAmountValue + fee)
    }
    
    var body: some View {
        NavigationStack {
            if isComplete {
                transferSuccessView
            } else {
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    // Soft orb
                    Circle()
                        .fill(GozColors.primaryPurple.opacity(0.06))
                        .frame(width: 250, height: 250)
                        .blur(radius: 90)
                        .offset(x: -80, y: -300)
                    
                    VStack(spacing: 0) {
                        // Progress
                        LightStepProgressBar(currentStep: currentStep, totalSteps: totalSteps)
                            .padding(.horizontal, 24)
                            .padding(.top, 16)
                        
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 24) {
                                switch currentStep {
                                case 0: amountStep
                                case 1: bankSelectionStep
                                case 2: recipientStep
                                case 3: reviewStep
                                default: EmptyView()
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 24)
                            .padding(.bottom, 120)
                        }
                        .dismissKeyboardOnScroll()
                        .keyboardDoneButton()
                        
                        // Bottom actions
                        bottomActions
                    }
                }
                .navigationTitle(stepTitle)
                .inlineNavigationBar()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(GozColors.gray)
                        }
                    }
                }
                .alert("Transfer Failed", isPresented: $showError) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text(errorMessage)
                }
                .task {
                    await ratesService.fetchRates()
                }
                .onChange(of: selectedBank) { _, _ in
                    fetchEstimate()
                }
            }
        }
    }
    
    private var stepTitle: String {
        switch currentStep {
        case 0: return "Amount"
        case 1: return "Select Bank"
        case 2: return "Recipient"
        case 3: return "Review & Send"
        default: return "Send Money"
        }
    }
    
    // MARK: - Step 1: Amount
    private var amountStep: some View {
        VStack(spacing: 20) {
            // Hero amount card with dual-currency display
            amountHeroCard
            
            // Quick amount chips
            amountQuickChips
            
            // Live conversion + fee breakdown
            if sendAmountValue > 0 {
                amountConversionCard
            }
            
            // Compliance footer
            amountComplianceFooter
        }
    }
    
    // MARK: Amount - Hero Card
    private var amountHeroCard: some View {
        VStack(spacing: 0) {
            // "YOU SEND" section with flag + currency
            VStack(spacing: 16) {
                HStack {
                    HStack(spacing: 8) {
                        FlagImage(appState.selectedCountryCode, size: 28)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1))
                        
                        Text(appState.selectedCurrencyCode)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.15)))
                    
                    Spacer()
                    
                    Text("YOU SEND")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                // Amount input
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(appState.selectedCurrencySymbol)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.7))
                    
                    TextField("0", text: $sendAmount)
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        #if !os(macOS)
                        .keyboardType(.decimalPad)
                        #endif
                        .multilineTextAlignment(.leading)
                        .tint(.white)
                    
                    if sendAmount.isEmpty {
                        Text(".00")
                            .font(.system(size: 56, weight: .black, design: .rounded))
                            .foregroundColor(.white.opacity(0.25))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(24)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL, style: .continuous)
                        .fill(
                            LinearGradient(
                                stops: [
                                    .init(color: Color(hex: "4A1A8A"), location: 0),
                                    .init(color: Color(hex: "6B2FA7"), location: 0.5),
                                    .init(color: Color(hex: "8B3EC2"), location: 1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    // Glossy highlight
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.12), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                    
                    // Subtle noise texture
                    NoiseOverlay(opacity: 0.04)
                        .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL, style: .continuous))
                    
                    // Floating orb
                    Circle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 140, height: 140)
                        .blur(radius: 40)
                        .offset(x: 80, y: -30)
                }
            )
            
            // Arrow bridge
            ZStack {
                Rectangle()
                    .fill(GozColors.border.opacity(0.3))
                    .frame(height: 1)
                
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 44, height: 44)
                        .shadow(color: GozColors.primaryPurple.opacity(0.2), radius: 10, y: 4)
                    
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [GozColors.primaryPurple.opacity(0.3), GozColors.accentPurple.opacity(0.1)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "arrow.down")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [GozColors.primaryPurple, GozColors.accentPurple],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
            }
            .padding(.vertical, -22)
            .zIndex(1)
            
            // "RECIPIENT GETS" section with Ethiopian flag
            VStack(spacing: 16) {
                HStack {
                    Text("RECIPIENT GETS")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundColor(GozColors.gray)
                    
                    Spacer()
                    
                    HStack(spacing: 8) {
                        FlagImage("ET", size: 28)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(GozColors.border, lineWidth: 0.5))
                        
                        Text("ETB")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(GozColors.dark.opacity(0.6))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(GozColors.backgroundLight))
                }
                
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    if sendAmountValue > 0 {
                        Text(formatCurrency(receiveAmount))
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .foregroundColor(GozColors.success)
                            .contentTransition(.numericText(value: receiveAmount))
                            .animation(.spring(response: 0.4), value: receiveAmount)
                    } else {
                        Text("0.00")
                            .font(.system(size: 38, weight: .black, design: .rounded))
                            .foregroundColor(GozColors.grayLight.opacity(0.4))
                    }
                    
                    Spacer()
                }
                
                // Live rate badge
                HStack(spacing: 6) {
                    Circle()
                        .fill(GozColors.success)
                        .frame(width: 6, height: 6)
                    Text("1 \(appState.selectedCurrencyCode) = \(String(format: "%.2f", selectedBank?.sellRate ?? 130.0)) ETB")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.gray)
                    
                    Spacer()
                    
                    Text("Live")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.success)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(GozColors.success.opacity(0.1)))
                }
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusXL, style: .continuous)
                    .fill(Color.white)
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL, style: .continuous))
        .shadow(color: GozColors.primaryPurple.opacity(0.12), radius: 20, y: 8)
        .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)
    }
    
    // MARK: Amount - Quick Chips
    private var amountQuickChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach([50, 100, 200, 500, 1000], id: \.self) { amount in
                    let isSelected = sendAmount == "\(amount)"
                    Button {
                        #if canImport(UIKit)
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        #endif
                        withAnimation(.spring(response: 0.3)) {
                            sendAmount = "\(amount)"
                        }
                    } label: {
                        Text("\(appState.selectedCurrencySymbol)\(amount)")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(isSelected ? .white : GozColors.primaryPurple)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(
                                Capsule()
                                    .fill(isSelected ? GozColors.primaryGradient : LinearGradient(colors: [Color.white], startPoint: .top, endPoint: .bottom))
                                    .shadow(
                                        color: isSelected ? GozColors.primaryPurple.opacity(0.3) : GozColors.primaryPurple.opacity(0.06),
                                        radius: isSelected ? 8 : 4,
                                        y: isSelected ? 3 : 2
                                    )
                            )
                            .overlay(
                                Capsule()
                                    .stroke(isSelected ? Color.clear : GozColors.primaryPurple.opacity(0.15), lineWidth: 1)
                            )
                    }
                }
            }
            .padding(.horizontal, 2)
            .padding(.vertical, 4)
        }
    }
    
    // MARK: Amount - Conversion & Fee Card
    private var amountConversionCard: some View {
        VStack(spacing: 0) {
            // Fee rows
            VStack(spacing: 14) {
                HStack {
                    HStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(GozColors.info.opacity(0.1))
                                .frame(width: 28, height: 28)
                            Image(systemName: "percent")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(GozColors.info)
                        }
                        Text("Transfer fee")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(GozColors.gray)
                    }
                    Spacer()
                    Text("\(appState.selectedCurrencySymbol)\(String(format: "%.2f", fee))")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(GozColors.dark)
                }
                
                HStack {
                    HStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(GozColors.success.opacity(0.1))
                                .frame(width: 28, height: 28)
                            Image(systemName: "arrow.left.arrow.right")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(GozColors.success)
                        }
                        Text("Exchange rate")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(GozColors.gray)
                    }
                    Spacer()
                    Text("\(String(format: "%.2f", selectedBank?.sellRate ?? 130.0))")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(GozColors.dark)
                }
                
                // Divider
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.clear, GozColors.border, Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)
                
                // Total
                HStack {
                    HStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(GozColors.primaryPurple.opacity(0.1))
                                .frame(width: 28, height: 28)
                            Image(systemName: "sum")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(GozColors.primaryPurple)
                        }
                        Text("Total you pay")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(GozColors.dark)
                    }
                    Spacer()
                    Text("\(appState.selectedCurrencySymbol)\(String(format: "%.2f", totalCost))")
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [GozColors.primaryPurple, GozColors.accentPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
            }
            .padding(18)
        }
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusLarge, style: .continuous)
                        .stroke(Color.white.opacity(0.6), lineWidth: 0.5)
                )
        )
        .shadow(color: GozColors.primaryPurple.opacity(0.06), radius: 12, y: 4)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
    
    // MARK: Amount - Compliance Footer
    private var amountComplianceFooter: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(GozColors.info.opacity(0.08))
                    .frame(width: 28, height: 28)
                Image(systemName: "shield.checkered")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(GozColors.info)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Daily $10,000 \u{2022} Monthly $50,000")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark.opacity(0.6))
                Text("FinCEN & NBE regulated")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
            }
            
            Spacer()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusMedium, style: .continuous)
                .fill(GozColors.info.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium, style: .continuous)
                        .stroke(GozColors.info.opacity(0.1), lineWidth: 0.5)
                )
        )
    }
    
    // MARK: - Step 2: Bank Selection
    private var bankSelectionStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Choose the recipient's bank")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(GozColors.dark)
            
            Text("Select where the money should be deposited")
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
            
            let sorted = banks.sorted { $0.sellRate > $1.sellRate }
            ForEach(Array(sorted.enumerated()), id: \.element.id) { index, bank in
                LightBankSelectionCard(
                    bank: bank,
                    sendAmount: sendAmountValue,
                    sendCurrency: appState.selectedCurrencyCode,
                    isSelected: selectedBank?.id == bank.id,
                    isBestRate: index == 0
                ) {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    #endif
                    withAnimation(.spring(response: 0.3)) {
                        selectedBank = bank
                    }
                }
            }
        }
    }
    
    // MARK: - Step 3: Recipient
    private var recipientStep: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Recipient Details")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                Text("Enter the recipient's bank account information")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            
            // Selected bank badge
            if let bank = selectedBank {
                HStack(spacing: 10) {
                    Image(bank.logoName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(GozColors.success.opacity(0.3), lineWidth: 0.5)
                        )
                    
                    Text(bank.name)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    
                    Spacer()
                    
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(GozColors.success)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(GozColors.success.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .stroke(GozColors.success.opacity(0.2), lineWidth: 1)
                        )
                )
            }
            
            LightTextField(placeholder: "Recipient Full Name", text: $recipientName, icon: "person.fill")
            LightTextField(placeholder: "Bank Account Number", text: $recipientAccount, icon: "creditcard.fill")
            LightTextField(placeholder: "Phone Number (optional)", text: $recipientPhone, icon: "phone.fill")
            
            // Purpose of transfer
            VStack(alignment: .leading, spacing: 10) {
                Text("Purpose of Transfer")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                
                Text("Required by international regulations")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(TransferPurpose.allCases, id: \.self) { purpose in
                        Button {
                            #if canImport(UIKit)
                            UISelectionFeedbackGenerator().selectionChanged()
                            #endif
                            withAnimation(.spring(response: 0.3)) {
                                selectedPurpose = purpose
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: purpose.icon)
                                    .font(.system(size: 13))
                                Text(purpose.displayName)
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                            }
                            .foregroundColor(selectedPurpose == purpose ? .white : GozColors.gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                    .fill(selectedPurpose == purpose ? GozColors.primaryPurple : Color.white)
                                    .shadow(color: selectedPurpose == purpose ? Color.clear : GozColors.primaryPurple.opacity(0.06), radius: 6, y: 2)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                            .stroke(
                                                selectedPurpose == purpose ? Color.clear : GozColors.border,
                                                lineWidth: 1
                                            )
                                    )
                            )
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Step 4: Review & Confirm
    private var reviewStep: some View {
        VStack(spacing: 20) {
            // Transfer summary card
            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    Text("YOU SEND")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundColor(GozColors.gray)
                    Text("\(appState.selectedCurrencySymbol)\(String(format: "%.2f", sendAmountValue))")
                        .font(.system(size: 36, weight: .bold, design: .monospaced))
                        .foregroundColor(GozColors.dark)
                    Text(appState.selectedCurrencyCode)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
                .background(GozColors.primaryPurple.opacity(0.03))
                
                ZStack {
                    Rectangle().fill(GozColors.border).frame(height: 0.5)
                    ZStack {
                        Circle()
                            .fill(GozColors.primaryPurple)
                            .frame(width: 40, height: 40)
                        Image(systemName: "arrow.down")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                VStack(spacing: 8) {
                    Text("RECIPIENT GETS")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundColor(GozColors.gray)
                    Text(formatCurrency(receiveAmount))
                        .font(.system(size: 30, weight: .bold, design: .monospaced))
                        .foregroundColor(GozColors.success)
                    Text("ETB")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            }
            .gozGlass(cornerRadius: GozShapes.radiusXL)
            .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusXL))
            .gozElevatedShadow()
            
            // Details
            VStack(spacing: 14) {
                LightReviewRow(label: "Recipient", value: recipientName)
                LightReviewRow(label: "Bank", value: selectedBank?.name ?? "")
                LightReviewRow(label: "Account", value: recipientAccount)
                LightReviewRow(label: "Exchange Rate", value: "1 \(appState.selectedCurrencyCode) = \(String(format: "%.2f", selectedBank?.sellRate ?? 0)) ETB")
                LightReviewRow(label: "Fee", value: "\(appState.selectedCurrencySymbol)\(String(format: "%.2f", fee))")
                LightReviewRow(label: "Purpose", value: selectedPurpose?.displayName ?? "")
                Rectangle().fill(GozColors.border).frame(height: 0.5)
                LightReviewRow(label: "Total Charged", value: "\(appState.selectedCurrencySymbol)\(String(format: "%.2f", totalCost))", isHighlighted: true)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                    .fill(Color.white)
                    .shadow(color: GozColors.primaryPurple.opacity(0.06), radius: 10, y: 4)
            )
            
            // Compliance notice
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "shield.checkered")
                    .foregroundColor(GozColors.success)
                    .font(.system(size: 14))
                Text("This transfer is monitored for compliance with AML/CFT regulations per FinCEN and NBE requirements. OFAC screening applied.")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusSmall)
                    .fill(GozColors.success.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusSmall)
                            .stroke(GozColors.success.opacity(0.15), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Success View
    private var transferSuccessView: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Celebration orbs
            Circle()
                .fill(GozColors.success.opacity(0.1))
                .frame(width: 300, height: 300)
                .blur(radius: 100)
                .offset(y: -100)
            
            Circle()
                .fill(GozColors.primaryPurple.opacity(0.06))
                .frame(width: 200, height: 200)
                .blur(radius: 70)
                .offset(x: -80, y: 200)
            
            // Confetti celebration
            CelebrationCanvas()
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Success animation
                ZStack {
                    Circle()
                        .fill(GozColors.success.opacity(0.08))
                        .frame(width: 140, height: 140)
                        .scaleEffect(successScale * 1.2)
                    
                    Circle()
                        .fill(GozColors.success.opacity(0.15))
                        .frame(width: 110, height: 110)
                        .scaleEffect(successScale)
                    
                    Circle()
                        .fill(GozColors.success)
                        .frame(width: 80, height: 80)
                        .shadow(color: GozColors.success.opacity(0.3), radius: 20, y: 8)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(successCheckOpacity)
                }
                
                VStack(spacing: 8) {
                    Text("Transfer Initiated!")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    
                    Text("Your transfer of $\(String(format: "%.2f", sendAmountValue)) to \(recipientName) is being processed.")
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                
                // Reference number
                VStack(spacing: 6) {
                    Text("REFERENCE NUMBER")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2)
                        .foregroundColor(GozColors.gray)
                    Text(transferReference.isEmpty ? "GP-\(String(format: "%08d", Int.random(in: 10000000...99999999)))" : transferReference)
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(GozColors.primaryPurple)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(GozColors.primaryPurple.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .stroke(GozColors.primaryPurple.opacity(0.15), lineWidth: 1)
                        )
                )
                
                // Estimated time
                HStack(spacing: 8) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(GozColors.info)
                    Text("Estimated delivery: 5-30 minutes")
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                
                Spacer()
                
                VStack(spacing: 12) {
                    GozPrimaryButton(title: "Done") {
                        dismiss()
                    }
                    
                    // View Receipt button
                    Button { showReceipt = true } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 14, weight: .semibold))
                            Text("View Receipt")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(GozColors.primaryPurple)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .fill(Color.white)
                                .shadow(color: GozColors.primaryPurple.opacity(0.08), radius: 10, y: 4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .stroke(GozColors.primaryPurple.opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                    
                    Button {
                        currentStep = 0
                        sendAmount = ""
                        selectedBank = nil
                        recipientName = ""
                        recipientAccount = ""
                        recipientPhone = ""
                        selectedPurpose = nil
                        isComplete = false
                    } label: {
                        Text("Send Another Transfer")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(GozColors.gray)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                successScale = 1.0
            }
            withAnimation(.easeOut(duration: 0.3).delay(0.4)) {
                successCheckOpacity = 1.0
            }
        }
        .sheet(isPresented: $showReceipt) {
            TransferReceiptView(transaction: completedTransaction)
        }
    }
    
    private var completedTransaction: Transaction {
        let ref = transferReference.isEmpty ? "GP-\(String(format: "%08d", Int.random(in: 10000000...99999999)))" : transferReference
        return Transaction(
            id: ref,
            senderName: "You",
            recipientName: recipientName,
            recipientBank: selectedBank?.name ?? "",
            recipientAccount: recipientAccount,
            sendAmount: sendAmountValue,
            sendCurrency: appState.selectedCurrencyCode,
            receiveAmount: receiveAmount,
            receiveCurrency: "ETB",
            exchangeRate: selectedBank?.sellRate ?? 130.0,
            fee: fee,
            totalAmount: totalCost,
            status: .processing,
            referenceNumber: ref,
            createdAt: Date(),
            completedAt: nil,
            purpose: selectedPurpose ?? .familySupport
        )
    }
    
    // MARK: - Bottom Actions
    private var bottomActions: some View {
        VStack(spacing: 12) {
            if currentStep < totalSteps - 1 {
                GozPrimaryButton(
                    title: "Continue",
                    icon: "arrow.right",
                    isDisabled: !isCurrentStepValid
                ) {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    #endif
                    withAnimation(.spring(response: 0.4)) {
                        currentStep += 1
                    }
                }
            } else {
                GozPrimaryButton(
                    title: "Confirm & Send",
                    icon: "lock.fill",
                    isLoading: isProcessing
                ) {
                    processTransfer()
                }
                .gozShimmer()
            }
            
            if currentStep > 0 {
                Button {
                    withAnimation(.spring(response: 0.4)) {
                        currentStep -= 1
                    }
                } label: {
                    Text("Back")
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
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(Color(hex: "F5F3FF").opacity(0.95))
                .blur(radius: 10)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    private var isCurrentStepValid: Bool {
        switch currentStep {
        case 0: return sendAmountValue >= 1 && sendAmountValue <= 10000
        case 1: return selectedBank != nil
        case 2: return !recipientName.isEmpty && !recipientAccount.isEmpty && selectedPurpose != nil
        case 3: return true
        default: return false
        }
    }
    
    private func processTransfer() {
        isProcessing = true
        Task {
            do {
                let response = try await transferService.createTransfer(
                    sendAmount: sendAmountValue,
                    sendCurrency: appState.selectedCurrencyCode,
                    recipientBankId: selectedBank?.id ?? "",
                    recipientName: recipientName,
                    recipientAccountNumber: recipientAccount,
                    recipientPhone: recipientPhone.isEmpty ? nil : recipientPhone,
                    purpose: selectedPurpose ?? .familySupport,
                    paymentMethodId: nil
                )
                await MainActor.run {
                    isProcessing = false
                    transferReference = response.referenceNumber
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    #endif
                    withAnimation(.spring(response: 0.5)) {
                        isComplete = true
                    }
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                    errorMessage = error.localizedDescription
                    showError = true
                    #if canImport(UIKit)
                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                    #endif
                }
            }
        }
    }
    
    private func fetchEstimate() {
        guard sendAmountValue > 0, let bank = selectedBank else { return }
        Task {
            do {
                estimate = try await transferService.getEstimate(
                    sendAmount: sendAmountValue,
                    sendCurrency: appState.selectedCurrencyCode,
                    recipientBankId: bank.id
                )
            } catch {
                // Use local calculation as fallback
            }
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "0.00"
    }
}

// MARK: - Light Supporting Views
struct LightStepProgressBar: View {
    let currentStep: Int
    let totalSteps: Int
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalSteps, id: \.self) { step in
                Capsule()
                    .fill(
                        step <= currentStep
                        ? LinearGradient(colors: [GozColors.primaryPurple, GozColors.accentPurple], startPoint: .leading, endPoint: .trailing)
                        : LinearGradient(colors: [GozColors.border], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(height: 4)
                    .animation(.spring(response: 0.4), value: currentStep)
            }
        }
    }
}

struct LightFeeRow: View {
    let label: String
    let value: String
    var isBold: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: isBold ? 14 : 13, weight: isBold ? .semibold : .regular, design: .rounded))
                .foregroundColor(isBold ? GozColors.dark : GozColors.gray)
            Spacer()
            Text(value)
                .font(.system(size: isBold ? 14 : 13, weight: isBold ? .semibold : .regular, design: .rounded))
                .foregroundColor(GozColors.dark)
        }
    }
}

struct LightReviewRow: View {
    let label: String
    let value: String
    var isHighlighted: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
            Spacer()
            Text(value)
                .font(.system(size: isHighlighted ? 15 : 13, weight: isHighlighted ? .bold : .medium, design: .rounded))
                .foregroundColor(isHighlighted ? GozColors.primaryPurple : GozColors.dark)
        }
    }
}

struct LightBankSelectionCard: View {
    let bank: EthiopianBank
    let sendAmount: Double
    var sendCurrency: String = "USD"
    let isSelected: Bool
    let isBestRate: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(bank.logoName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(isSelected ? GozColors.primaryPurple.opacity(0.3) : GozColors.border.opacity(0.3), lineWidth: 0.5)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(bank.name)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(GozColors.dark)
                            .lineLimit(1)
                        
                        if isBestRate {
                            Text("BEST")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(GozColors.success))
                        }
                    }
                    Text("Rate: 1 \(sendCurrency) = \(String(format: "%.2f", bank.sellRate)) ETB")
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    let receive = sendAmount * bank.sellRate
                    let formatter = NumberFormatter()
                    let _ = formatter.numberStyle = .decimal
                    let _ = formatter.maximumFractionDigits = 2
                    Text("\(formatter.string(from: NSNumber(value: receive)) ?? "0") ETB")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(isBestRate ? GozColors.success : GozColors.dark)
                }
                
                // Radio button
                ZStack {
                    Circle()
                        .stroke(isSelected ? GozColors.primaryPurple : GozColors.border, lineWidth: 2)
                        .frame(width: 22, height: 22)
                    
                    if isSelected {
                        Circle()
                            .fill(GozColors.primaryGradient)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                    .fill(Color.white)
                    .shadow(color: isSelected ? GozColors.primaryPurple.opacity(0.1) : GozColors.primaryPurple.opacity(0.05), radius: 10, y: 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                            .stroke(
                                isSelected ? GozColors.primaryPurple.opacity(0.4) : GozColors.border.opacity(0.5),
                                lineWidth: isSelected ? 1.5 : 0.5
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SendMoneyView()
        .environment(AppStateManager())
}
