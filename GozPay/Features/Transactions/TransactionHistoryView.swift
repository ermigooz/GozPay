//
//  TransactionHistoryView.swift
//  GozPay
//
//  Premium light transaction history with filtering and elegant cards
//

import SwiftUI

struct TransactionHistoryView: View {
    @State private var selectedFilter: TransactionFilter = .all
    @State private var transactions: [Transaction] = Transaction.sampleTransactions
    @State private var selectedTransaction: Transaction?
    
    // Pagination state
    @State private var currentPage = 1
    @State private var hasMorePages = true
    @State private var isLoadingMore = false
    
    private let pageSize = 20
    
    enum TransactionFilter: String, CaseIterable {
        case all = "All"
        case completed = "Completed"
        case processing = "Processing"
        case failed = "Failed"
        
        /// API status parameter for server-side filtering
        var statusParam: String? {
            switch self {
            case .all: return nil
            case .completed: return "completed"
            case .processing: return "processing"
            case .failed: return "failed"
            }
        }
    }
    
    private var filteredTransactions: [Transaction] {
        switch selectedFilter {
        case .all: return transactions
        case .completed: return transactions.filter { $0.status == .completed }
        case .processing: return transactions.filter { $0.status == .processing }
        case .failed: return transactions.filter { $0.status == .failed }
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
                
                // Soft orb
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.06))
                    .frame(width: 250, height: 250)
                    .blur(radius: 90)
                    .offset(x: 80, y: -320)
                
                VStack(spacing: 0) {
                    statsHeader
                    filterTabs
                    
                    if filteredTransactions.isEmpty {
                        emptyState
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 0) {
                                ForEach(filteredTransactions) { transaction in
                                    Button {
                                        selectedTransaction = transaction
                                    } label: {
                                        LightHistoryRow(transaction: transaction)
                                    }
                                    .buttonStyle(.plain)
                                    .onAppear {
                                        // Trigger next page load when the last few items appear
                                        if transaction.id == filteredTransactions.last?.id {
                                            loadMoreIfNeeded()
                                        }
                                    }
                                    
                                    // Divider between rows
                                    if transaction.id != filteredTransactions.last?.id {
                                        Rectangle()
                                            .fill(GozColors.border.opacity(0.5))
                                            .frame(height: 0.5)
                                            .padding(.horizontal, 24)
                                    }
                                }
                                
                                // Loading more indicator
                                if isLoadingMore {
                                    HStack {
                                        Spacer()
                                        ProgressView()
                                            .tint(GozColors.primaryPurple)
                                            .padding(.vertical, 20)
                                        Spacer()
                                    }
                                }
                            }
                            .padding(.bottom, 120)
                        }
                    }
                }
            }
            .navigationTitle("Transaction History")
            .inlineNavigationBar()
            .refreshable {
                #if canImport(UIKit)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                #endif
                await refreshTransactions()
            }
            .onChange(of: selectedFilter) { _, _ in
                resetAndReload()
            }
            .sheet(item: $selectedTransaction) { transaction in
                TransactionDetailView(transaction: transaction)
            }
        }
    }
    
    // MARK: - Pagination
    
    private func loadMoreIfNeeded() {
        guard hasMorePages, !isLoadingMore else { return }
        isLoadingMore = true
        Task {
            // In demo mode, simulate loading more
            try? await Task.sleep(nanoseconds: 600_000_000)
            await MainActor.run {
                // Demo: append another batch of sample data with unique IDs
                let newBatch = Transaction.sampleTransactions.enumerated().map { index, tx in
                    var copy = tx
                    copy = Transaction(
                        id: "\(tx.id)-page\(currentPage + 1)-\(index)",
                        senderName: tx.senderName,
                        recipientName: tx.recipientName,
                        recipientBank: tx.recipientBank,
                        recipientAccount: tx.recipientAccount,
                        sendAmount: tx.sendAmount,
                        sendCurrency: tx.sendCurrency,
                        receiveAmount: tx.receiveAmount,
                        receiveCurrency: tx.receiveCurrency,
                        exchangeRate: tx.exchangeRate,
                        fee: tx.fee,
                        totalAmount: tx.totalAmount,
                        status: tx.status,
                        referenceNumber: tx.referenceNumber,
                        createdAt: Calendar.current.date(byAdding: .day, value: -(currentPage * 15 + index * 2), to: Date()) ?? tx.createdAt,
                        completedAt: tx.completedAt,
                        purpose: tx.purpose
                    )
                    return copy
                }
                transactions.append(contentsOf: newBatch)
                currentPage += 1
                // Demo: stop after 3 pages to avoid infinite loading
                if currentPage >= 3 {
                    hasMorePages = false
                }
                isLoadingMore = false
            }
        }
    }
    
    private func refreshTransactions() async {
        currentPage = 1
        hasMorePages = true
        try? await Task.sleep(nanoseconds: 800_000_000)
        transactions = Transaction.sampleTransactions
    }
    
    private func resetAndReload() {
        currentPage = 1
        hasMorePages = true
        transactions = Transaction.sampleTransactions
    }
    
    // MARK: - Stats Header
    private var statsHeader: some View {
        HStack(spacing: 12) {
            LightStatCard(title: "This Month", value: "$1,250.00", subtitle: "4 transfers", color: GozColors.primaryPurple)
            LightStatCard(title: "Total Sent", value: "$8,450.00", subtitle: "23 transfers", color: GozColors.success)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }
    
    // MARK: - Filter Tabs
    private var filterTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TransactionFilter.allCases, id: \.self) { filter in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(selectedFilter == filter ? .white : GozColors.gray)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                ZStack {
                                    Capsule()
                                        .fill(selectedFilter == filter ? GozColors.primaryPurple : .clear)
                                    if selectedFilter != filter {
                                        Capsule()
                                            .fill(.ultraThinMaterial)
                                            .opacity(0.8)
                                        Capsule()
                                            .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                                    }
                                }
                            )
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.08))
                    .frame(width: 80, height: 80)
                Image(systemName: "clock.badge.questionmark")
                    .font(.system(size: 32))
                    .foregroundColor(GozColors.primaryPurple.opacity(0.6))
            }
            Text("No transactions found")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(GozColors.dark)
            Text("Your transfers will appear here")
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
            Spacer()
        }
    }
}

// MARK: - Light Stat Card
struct LightStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1)
                .foregroundColor(GozColors.gray)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(GozColors.dark)
            Text(subtitle)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gozTintedGlass(tint: color, cornerRadius: GozShapes.radiusLarge)
        .gozCardShadow()
    }
}

// MARK: - Light History Row
struct LightHistoryRow: View {
    let transaction: Transaction
    
    var body: some View {
        HStack(spacing: 0) {
            // Status accent bar
            RoundedRectangle(cornerRadius: 1.5)
                .fill(statusColor)
                .frame(width: 3)
                .padding(.vertical, 10)
                .padding(.trailing, 10)
            
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(statusBackgroundColor)
                        .frame(width: 44, height: 44)
                    Image(systemName: statusIcon)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(statusColor)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(transaction.recipientName)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    HStack(spacing: 4) {
                        Text(transaction.recipientBank)
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundColor(GozColors.gray)
                        Text("\u{2022}")
                            .foregroundColor(GozColors.grayLight)
                        Text(formatDate(transaction.createdAt))
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundColor(GozColors.gray)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("-$\(String(format: "%.2f", transaction.sendAmount))")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(GozColors.dark)
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 5, height: 5)
                        Text(transaction.status.displayName)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(statusColor)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }
    
    private var statusColor: Color {
        switch transaction.status {
        case .completed: return GozColors.success
        case .processing, .payoutInitiated: return GozColors.warning
        case .failed: return GozColors.danger
        case .initiated: return GozColors.info
        case .cancelled: return GozColors.grayLight
        case .refunded: return GozColors.accentPurple
        case .pendingCompliance, .held: return GozColors.warning
        }
    }
    
    private var statusBackgroundColor: Color {
        statusColor.opacity(0.1)
    }
    
    private var statusIcon: String {
        switch transaction.status {
        case .completed: return "checkmark"
        case .processing, .payoutInitiated: return "clock"
        case .failed: return "xmark"
        case .initiated: return "arrow.up.right"
        case .cancelled: return "slash.circle"
        case .refunded: return "arrow.uturn.left"
        case .pendingCompliance: return "eye"
        case .held: return "hand.raised"
        }
    }
    
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()
    
    private func formatDate(_ date: Date) -> String {
        Self.dateFormatter.string(from: date)
    }
}

// MARK: - Transaction Detail View
struct TransactionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let transaction: Transaction
    @State private var showReceipt = false
    
    private var sendCurrencySymbol: String {
        SendingCountry.supportedCountries.first(where: { $0.currencyCode == transaction.sendCurrency })?.currencySymbol ?? "$"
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
                
                Circle()
                    .fill(statusColor.opacity(0.08))
                    .frame(width: 200, height: 200)
                    .blur(radius: 80)
                    .offset(y: -200)
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Status header
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(statusColor.opacity(0.1))
                                    .frame(width: 72, height: 72)
                                Image(systemName: statusIconLarge)
                                    .font(.system(size: 28, weight: .semibold))
                                    .foregroundColor(statusColor)
                            }
                            
                            Text(transaction.status.displayName)
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundColor(statusColor)
                            
                            Text(transaction.referenceNumber)
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule().fill(GozColors.primaryPurple.opacity(0.06))
                                )
                        }
                        .padding(.top, 16)
                        
                        // Amount card
                        VStack(spacing: 4) {
                            Text("AMOUNT SENT")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                            Text("\(sendCurrencySymbol)\(String(format: "%.2f", transaction.sendAmount))")
                                .font(.system(size: 36, weight: .bold, design: .monospaced))
                                .foregroundColor(GozColors.dark)
                            
                            Image(systemName: "arrow.down")
                                .foregroundColor(GozColors.grayLight)
                                .padding(.vertical, 4)
                            
                            Text("RECIPIENT RECEIVES")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(2)
                                .foregroundColor(GozColors.gray)
                            Text("\(formatCurrency(transaction.receiveAmount)) ETB")
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(GozColors.success)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(
                            RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                                .fill(Color.white)
                                .shadow(color: GozColors.primaryPurple.opacity(0.06), radius: 15, y: 5)
                        )
                        .padding(.horizontal, 24)
                        
                        // Details
                        VStack(spacing: 14) {
                            LightDetailRow(label: "Recipient", value: transaction.recipientName)
                            LightDetailRow(label: "Bank", value: transaction.recipientBank)
                            LightDetailRow(label: "Account", value: transaction.recipientAccount)
                            LightDetailRow(label: "Exchange Rate", value: "1 \(transaction.sendCurrency) = \(String(format: "%.2f", transaction.exchangeRate)) ETB")
                            LightDetailRow(label: "Fee", value: "\(sendCurrencySymbol)\(String(format: "%.2f", transaction.fee))")
                            LightDetailRow(label: "Total Charged", value: "\(sendCurrencySymbol)\(String(format: "%.2f", transaction.totalAmount))")
                            LightDetailRow(label: "Purpose", value: transaction.purpose.displayName)
                            LightDetailRow(label: "Date", value: formatDateTime(transaction.createdAt))
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                                .fill(Color.white)
                                .shadow(color: GozColors.primaryPurple.opacity(0.06), radius: 10, y: 4)
                        )
                        .padding(.horizontal, 24)
                        
                        // Actions
                        VStack(spacing: 12) {
                            // Share receipt
                            Button {
                                showReceipt = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "doc.text")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text("View Receipt")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .fill(GozColors.primaryGradient)
                                )
                            }
                            
                            GozSecondaryButton(title: "Send Again", icon: "arrow.counterclockwise") {
                                #if canImport(UIKit)
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                #endif
                                ToastManager.shared.info("Coming soon", message: "This feature is being built")
                            }
                            
                            Button {
                                ToastManager.shared.info("Support", message: "Contact support@airx.app")
                            } label: {
                                Text("Report an Issue")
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
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Transfer Details")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(GozColors.grayLight)
                    }
                }
            }
            .sheet(isPresented: $showReceipt) {
                TransferReceiptView(transaction: transaction)
            }
        }
    }
    
    private var statusColor: Color {
        switch transaction.status {
        case .completed: return GozColors.success
        case .processing: return GozColors.warning
        case .failed: return GozColors.danger
        default: return GozColors.info
        }
    }
    
    private var statusIconLarge: String {
        switch transaction.status {
        case .completed: return "checkmark.circle.fill"
        case .processing: return "clock.fill"
        case .failed: return "xmark.circle.fill"
        default: return "info.circle.fill"
        }
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "0.00"
    }
    
    private static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
        return formatter
    }()
    
    private func formatDateTime(_ date: Date) -> String {
        Self.dateTimeFormatter.string(from: date)
    }
}

// MARK: - Light Detail Row
struct LightDetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(GozColors.dark)
        }
    }
}

// MARK: - Sample Data
extension Transaction {
    static let sampleTransactions: [Transaction] = [
        Transaction(
            id: "1", senderName: "Abebe Kebede", recipientName: "Abeba Mekonnen",
            recipientBank: "CBE", recipientAccount: "1000123456789",
            sendAmount: 250, sendCurrency: "USD", receiveAmount: 32562.50, receiveCurrency: "ETB",
            exchangeRate: 130.25, fee: 4.99, totalAmount: 254.99,
            status: .completed, referenceNumber: "GP-20260325001",
            createdAt: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            completedAt: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
            purpose: .familySupport
        ),
        Transaction(
            id: "2", senderName: "Abebe Kebede", recipientName: "Yohannes Tadesse",
            recipientBank: "Awash Bank", recipientAccount: "0123456789012",
            sendAmount: 500, sendCurrency: "USD", receiveAmount: 65100, receiveCurrency: "ETB",
            exchangeRate: 130.20, fee: 4.99, totalAmount: 504.99,
            status: .processing, referenceNumber: "GP-20260324002",
            createdAt: Calendar.current.date(byAdding: .day, value: -4, to: Date())!,
            completedAt: nil,
            purpose: .education
        ),
        Transaction(
            id: "3", senderName: "Abebe Kebede", recipientName: "Sara Bekele",
            recipientBank: "Dashen Bank", recipientAccount: "2345678901234",
            sendAmount: 150, sendCurrency: "USD", receiveAmount: 19492.50, receiveCurrency: "ETB",
            exchangeRate: 129.95, fee: 4.99, totalAmount: 154.99,
            status: .completed, referenceNumber: "GP-20260322003",
            createdAt: Calendar.current.date(byAdding: .day, value: -6, to: Date())!,
            completedAt: Calendar.current.date(byAdding: .day, value: -6, to: Date())!,
            purpose: .medicalExpenses
        ),
        Transaction(
            id: "4", senderName: "Abebe Kebede", recipientName: "Dawit Haile",
            recipientBank: "Bank of Abyssinia", recipientAccount: "3456789012345",
            sendAmount: 350, sendCurrency: "USD", receiveAmount: 45587.50, receiveCurrency: "ETB",
            exchangeRate: 130.25, fee: 4.99, totalAmount: 354.99,
            status: .completed, referenceNumber: "GP-20260320004",
            createdAt: Calendar.current.date(byAdding: .day, value: -8, to: Date())!,
            completedAt: Calendar.current.date(byAdding: .day, value: -8, to: Date())!,
            purpose: .familySupport
        ),
        Transaction(
            id: "5", senderName: "Abebe Kebede", recipientName: "Tigist Alemu",
            recipientBank: "Wegagen Bank", recipientAccount: "4567890123456",
            sendAmount: 100, sendCurrency: "USD", receiveAmount: 12980, receiveCurrency: "ETB",
            exchangeRate: 129.80, fee: 4.99, totalAmount: 104.99,
            status: .failed, referenceNumber: "GP-20260318005",
            createdAt: Calendar.current.date(byAdding: .day, value: -10, to: Date())!,
            completedAt: nil,
            purpose: .giftDonation
        ),
    ]
}

#Preview {
    TransactionHistoryView()
}
