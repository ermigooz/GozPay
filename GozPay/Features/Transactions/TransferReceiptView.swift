//
//  TransferReceiptView.swift
//  GozPay
//
//  Shareable transfer receipt with PDF/image export
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct TransferReceiptView: View {
    let transaction: Transaction
    @Environment(\.dismiss) private var dismiss
    
    private var sendCurrencySymbol: String {
        SendingCountry.supportedCountries.first(where: { $0.currencyCode == transaction.sendCurrency })?.currencySymbol ?? "$"
    }
    @State private var showShareSheet = false
    #if os(iOS)
    @State private var receiptImage: UIImage?
    #endif
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "F5F3FF").ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        receiptContent
                            .padding(.top, 16)
                            .padding(.bottom, 24)
                        
                        // Action buttons
                        VStack(spacing: 12) {
                            Button {
                                shareReceipt()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text("Share Receipt")
                                        .font(.system(size: 16, weight: .bold, design: .rounded))
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .fill(GozColors.primaryGradient)
                                )
                            }
                            
                            Button {
                                saveToPhotos()
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "photo.on.rectangle")
                                        .font(.system(size: 15, weight: .semibold))
                                    Text("Save as Image")
                                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                                }
                                .foregroundColor(GozColors.primaryPurple)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                        .fill(Color.white)
                                        .shadow(color: GozColors.primaryPurple.opacity(0.08), radius: 8, y: 3)
                                )
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Receipt")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(GozColors.grayLight)
                    }
                }
            }
            #if os(iOS)
            .sheet(isPresented: $showShareSheet) {
                if let image = receiptImage {
                    ShareSheet(items: [image])
                }
            }
            #endif
        }
    }
    
    // MARK: - Receipt Content
    
    private var receiptContent: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                AirXInlineLogo(size: 24)
                
                Text("TRANSFER RECEIPT")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundColor(GozColors.gray)
                
                // Status badge
                HStack(spacing: 6) {
                    Image(systemName: statusIcon)
                        .font(.system(size: 11))
                    Text(transaction.status.displayName)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                }
                .foregroundColor(statusColor)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(statusColor.opacity(0.1))
                )
            }
            .padding(.vertical, 24)
            
            // Dashed divider
            DashedDivider()
                .padding(.horizontal, 24)
            
            // Amount section
            VStack(spacing: 8) {
                Text("\(sendCurrencySymbol)\(String(format: "%.2f", transaction.sendAmount))")
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundColor(GozColors.dark)
                
                Image(systemName: "arrow.down")
                    .font(.system(size: 14))
                    .foregroundColor(GozColors.grayLight)
                    .padding(.vertical, 4)
                
                Text("\(formatCurrency(transaction.receiveAmount)) ETB")
                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                    .foregroundColor(GozColors.success)
            }
            .padding(.vertical, 20)
            
            DashedDivider()
                .padding(.horizontal, 24)
            
            // Details
            VStack(spacing: 14) {
                ReceiptRow(label: "Reference", value: transaction.referenceNumber)
                ReceiptRow(label: "Recipient", value: transaction.recipientName)
                ReceiptRow(label: "Bank", value: transaction.recipientBank)
                ReceiptRow(label: "Account", value: maskAccount(transaction.recipientAccount))
                ReceiptRow(label: "Exchange Rate", value: "1 \(transaction.sendCurrency) = \(String(format: "%.2f", transaction.exchangeRate)) ETB")
                ReceiptRow(label: "Fee", value: "\(sendCurrencySymbol)\(String(format: "%.2f", transaction.fee))")
                ReceiptRow(label: "Total Charged", value: "\(sendCurrencySymbol)\(String(format: "%.2f", transaction.totalAmount))", isBold: true)
                ReceiptRow(label: "Purpose", value: transaction.purpose.displayName)
                ReceiptRow(label: "Date", value: formatDate(transaction.createdAt))
            }
            .padding(24)
            
            DashedDivider()
                .padding(.horizontal, 24)
            
            // Footer
            VStack(spacing: 8) {
                Text("Thank you for using AirX")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(GozColors.gray)
                
                HStack(spacing: 16) {
                    FooterBadge(text: "FinCEN Registered")
                    FooterBadge(text: "NBE Licensed")
                }
                
                Text("support@airx.app")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.grayLight)
            }
            .padding(.vertical, 20)
        }
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                .fill(Color.white)
                .shadow(color: GozColors.primaryPurple.opacity(0.08), radius: 16, y: 6)
        )
        .padding(.horizontal, 24)
    }
    
    // MARK: - Helpers
    
    private var statusColor: Color {
        switch transaction.status {
        case .completed: return GozColors.success
        case .processing: return GozColors.warning
        case .failed: return GozColors.danger
        default: return GozColors.info
        }
    }
    
    private var statusIcon: String {
        switch transaction.status {
        case .completed: return "checkmark.circle.fill"
        case .processing: return "clock.fill"
        case .failed: return "xmark.circle.fill"
        default: return "info.circle.fill"
        }
    }
    
    private func maskAccount(_ account: String) -> String {
        guard account.count > 4 else { return account }
        return String(repeating: "*", count: account.count - 4) + account.suffix(4)
    }
    
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "0.00"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy 'at' h:mm a"
        return formatter.string(from: date)
    }
    
    // MARK: - Share Actions
    
    #if os(iOS)
    @MainActor
    private func renderReceiptImage() -> UIImage? {
        let renderer = ImageRenderer(content: receiptContent.frame(width: 390))
        renderer.scale = 3.0
        return renderer.uiImage
    }
    
    private func shareReceipt() {
        receiptImage = renderReceiptImage()
        if receiptImage != nil {
            showShareSheet = true
        }
    }
    
    private func saveToPhotos() {
        guard let image = renderReceiptImage() else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        ToastManager.shared.success("Saved", message: "Receipt saved to Photos")
    }
    #else
    private func shareReceipt() {}
    private func saveToPhotos() {}
    #endif
}

// MARK: - Receipt Row

struct ReceiptRow: View {
    let label: String
    let value: String
    var isBold: Bool = false
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(GozColors.gray)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: isBold ? .bold : .medium, design: isBold ? .monospaced : .rounded))
                .foregroundColor(GozColors.dark)
                .lineLimit(1)
        }
    }
}

// MARK: - Dashed Divider

struct DashedDivider: View {
    var body: some View {
        Path { path in
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: 400, y: 0))
        }
        .stroke(style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
        .foregroundColor(GozColors.border.opacity(0.5))
        .frame(height: 1)
    }
}

// MARK: - Footer Badge

struct FooterBadge: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 9, weight: .semibold, design: .rounded))
            .foregroundColor(GozColors.primaryPurple)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(
                Capsule().fill(GozColors.primaryPurple.opacity(0.08))
            )
    }
}

// MARK: - Share Sheet (iOS)

#if os(iOS)
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
#endif

#Preview {
    TransferReceiptView(transaction: Transaction.sampleTransactions[0])
}
