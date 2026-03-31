//
//  RecipientsView.swift
//  GozPay
//
//  Manage saved recipients
//

import SwiftUI

struct RecipientsView: View {
    @State private var recipients: [Recipient] = Recipient.sampleRecipients
    @State private var searchText = ""
    @State private var showAddRecipient = false
    @State private var editingRecipient: Recipient?
    @State private var recipientToDelete: Recipient?
    @State private var showDeleteConfirmation = false
    
    private var filteredRecipients: [Recipient] {
        if searchText.isEmpty {
            return recipients
        }
        return recipients.filter {
            $0.fullName.localizedCaseInsensitiveContains(searchText) ||
            $0.bankName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    private var favoriteRecipients: [Recipient] {
        filteredRecipients.filter { $0.isFavorite }
    }
    
    private var otherRecipients: [Recipient] {
        filteredRecipients.filter { !$0.isFavorite }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Search bar
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(GozColors.grayLight)
                        TextField("Search recipients...", text: $searchText)
                            .font(GozTypography.bodyMedium())
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 48)
                    .gozGlass(cornerRadius: GozShapes.radiusMedium)
                    .padding(.horizontal, 24)
                    
                    // Favorites
                    if !favoriteRecipients.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Favorites")
                                .font(GozTypography.heading3())
                                .foregroundColor(GozColors.dark)
                                .padding(.horizontal, 24)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    // Add new
                                    Button { showAddRecipient = true } label: {
                                        VStack(spacing: 8) {
                                            ZStack {
                                                Circle()
                                                    .stroke(GozColors.border, style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                                                    .frame(width: 56, height: 56)
                                                Image(systemName: "plus")
                                                    .font(.system(size: 18, weight: .semibold))
                                                    .foregroundColor(GozColors.primaryPurple)
                                            }
                                            Text("Add New")
                                                .font(GozTypography.labelSmall())
                                                .foregroundColor(GozColors.gray)
                                        }
                                    }
                                    
                                    ForEach(favoriteRecipients) { recipient in
                                        VStack(spacing: 8) {
                                            ZStack {
                                                Circle()
                                                    .fill(.clear)
                                                    .frame(width: 56, height: 56)
                                                    .gozTintedGlass(tint: GozColors.primaryPurple, cornerRadius: 28)
                                                Text(String(recipient.firstName.prefix(1)) + String(recipient.lastName.prefix(1)))
                                                    .font(GozTypography.labelLarge())
                                                    .foregroundColor(GozColors.primaryPurple)
                                            }
                                            Text(recipient.firstName)
                                                .font(GozTypography.labelSmall())
                                                .foregroundColor(GozColors.dark)
                                                .lineLimit(1)
                                        }
                                        .frame(width: 64)
                                    }
                                }
                                .padding(.horizontal, 24)
                            }
                        }
                    }
                    
                    // All recipients
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("All Recipients")
                                .font(GozTypography.heading3())
                                .foregroundColor(GozColors.dark)
                            Spacer()
                            Text("\(filteredRecipients.count)")
                                .font(GozTypography.labelSmall())
                                .foregroundColor(GozColors.gray)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(GozColors.backgroundLight))
                        }
                        .padding(.horizontal, 24)
                        
                        if filteredRecipients.isEmpty {
                            recipientsEmptyState
                                .padding(.horizontal, 24)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(otherRecipients.enumerated()), id: \.element.id) { index, recipient in
                                    RecipientRow(
                                        recipient: recipient,
                                        onSend: { },
                                        onToggleFavorite: { toggleFavorite(recipient) },
                                        onEdit: { editingRecipient = recipient },
                                        onDelete: {
                                            recipientToDelete = recipient
                                            showDeleteConfirmation = true
                                        }
                                    )
                                    if index < otherRecipients.count - 1 {
                                        Divider().padding(.horizontal, 16)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                            .gozPremiumCard()
                            .padding(.horizontal, 24)
                        }
                    }
                }
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
            .background(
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
                        .blur(radius: 90)
                        .offset(x: 80, y: -350)
                    
                    Circle()
                        .fill(GozColors.accentPurple.opacity(0.06))
                        .frame(width: 200, height: 200)
                        .blur(radius: 70)
                        .offset(x: -60, y: -200)
                }
            )
            .navigationTitle("Recipients")
            .refreshable {
                #if canImport(UIKit)
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                #endif
                try? await Task.sleep(nanoseconds: 600_000_000)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showAddRecipient = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(GozColors.primaryPurple)
                    }
                }
            }
            .sheet(isPresented: $showAddRecipient) {
                AddRecipientView { newRecipient in
                    recipients.append(newRecipient)
                }
            }
            .sheet(item: $editingRecipient) { recipient in
                EditRecipientView(recipient: recipient) { updated in
                    if let idx = recipients.firstIndex(where: { $0.id == updated.id }) {
                        recipients[idx] = updated
                    }
                }
            }
            .alert("Delete Recipient", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    if let r = recipientToDelete {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            recipients.removeAll { $0.id == r.id }
                        }
                        #if canImport(UIKit)
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        #endif
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to remove \(recipientToDelete?.fullName ?? "this recipient")?")
            }
        }
    }
    
    @ViewBuilder
    private var recipientsEmptyState: some View {
        if recipients.isEmpty {
            GozEmptyState(
                icon: "person.2",
                title: "No Recipients Yet",
                message: "Add your first recipient to start sending money to Ethiopia",
                actionTitle: "Add Recipient",
                action: { showAddRecipient = true }
            )
        } else {
            GozEmptyState(
                icon: "magnifyingglass",
                title: "No Results",
                message: "No recipients match \"\(searchText)\""
            )
        }
    }
    
    private func toggleFavorite(_ recipient: Recipient) {
        if let idx = recipients.firstIndex(where: { $0.id == recipient.id }) {
            withAnimation(.spring(response: 0.3)) {
                recipients[idx].isFavorite.toggle()
            }
            #if canImport(UIKit)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            #endif
        }
    }
}

// MARK: - Recipient Row
struct RecipientRow: View {
    let recipient: Recipient
    var onSend: () -> Void = { }
    var onToggleFavorite: () -> Void = { }
    var onEdit: () -> Void = { }
    var onDelete: () -> Void = { }
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(GozColors.primaryLight)
                    .frame(width: 48, height: 48)
                Text(String(recipient.firstName.prefix(1)) + String(recipient.lastName.prefix(1)))
                    .font(GozTypography.labelMedium())
                    .foregroundColor(GozColors.primaryPurple)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(recipient.fullName)
                        .font(GozTypography.labelMedium())
                        .foregroundColor(GozColors.dark)
                    if recipient.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(GozColors.warning)
                    }
                }
                Text("\(recipient.bankName) \u{2022} \(recipient.accountNumber.prefix(4))****")
                    .font(GozTypography.caption())
                    .foregroundColor(GozColors.gray)
            }
            
            Spacer()
            
            Button(action: onSend) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 14))
                    .foregroundColor(GozColors.primaryPurple)
                    .padding(10)
                    .background(Circle().fill(GozColors.primaryLight))
            }
        }
        .padding(16)
        .contentShape(Rectangle())
        .contextMenu {
            Button { onEdit() } label: {
                Label("Edit", systemImage: "pencil")
            }
            Button { onToggleFavorite() } label: {
                Label(
                    recipient.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                    systemImage: recipient.isFavorite ? "star.slash" : "star.fill"
                )
            }
            Divider()
            Button(role: .destructive) { onDelete() } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Add Recipient
struct AddRecipientView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var bankName = ""
    @State private var accountNumber = ""
    @State private var phone = ""
    @State private var showBankPicker = false
    
    var onAdd: (Recipient) -> Void
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(GozColors.primaryLight)
                            .frame(width: 80, height: 80)
                        if !firstName.isEmpty || !lastName.isEmpty {
                            Text(String(firstName.prefix(1)) + String(lastName.prefix(1)))
                                .font(GozTypography.heading1())
                                .foregroundColor(GozColors.primaryPurple)
                        } else {
                            Image(systemName: "person.fill")
                                .font(.system(size: 28))
                                .foregroundColor(GozColors.primaryPurple)
                        }
                    }
                    .padding(.top, 16)
                    
                    GozTextField(placeholder: "First Name", text: $firstName, icon: "person.fill")
                    GozTextField(placeholder: "Last Name", text: $lastName, icon: "person.fill")
                    
                    // Bank selector
                    Button { showBankPicker = true } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "building.columns.fill")
                                .foregroundColor(bankName.isEmpty ? GozColors.grayLight : GozColors.primaryPurple)
                                .frame(width: 24)
                            Text(bankName.isEmpty ? "Select Bank" : bankName)
                                .font(GozTypography.bodyMedium())
                                .foregroundColor(bankName.isEmpty ? GozColors.grayLight : GozColors.dark)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(GozColors.grayLight)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .fill(GozColors.backgroundLight)
                        )
                    }
                    
                    GozTextField(placeholder: "Account Number", text: $accountNumber, icon: "creditcard.fill")
                    GozTextField(placeholder: "Phone (optional)", text: $phone, icon: "phone.fill")
                }
                .padding(.horizontal, 24)
            }
            .dismissKeyboardOnScroll()
            .keyboardDoneButton()
            .background(GozColors.white)
            .navigationTitle("Add Recipient")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(GozColors.gray)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let recipient = Recipient(
                            id: UUID().uuidString,
                            firstName: firstName,
                            lastName: lastName,
                            bankName: bankName,
                            bankCode: "",
                            accountNumber: accountNumber,
                            phone: phone.isEmpty ? nil : phone,
                            city: nil,
                            isFavorite: false
                        )
                        onAdd(recipient)
                        dismiss()
                    }
                    .font(GozTypography.labelLarge())
                    .foregroundColor(GozColors.primaryPurple)
                    .disabled(firstName.isEmpty || lastName.isEmpty || bankName.isEmpty || accountNumber.isEmpty)
                }
            }
            .sheet(isPresented: $showBankPicker) {
                BankPickerView(selectedBank: $bankName)
            }
        }
    }
}

// MARK: - Edit Recipient
struct EditRecipientView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var firstName: String
    @State private var lastName: String
    @State private var bankName: String
    @State private var accountNumber: String
    @State private var phone: String
    @State private var showBankPicker = false
    
    let recipient: Recipient
    var onSave: (Recipient) -> Void
    
    init(recipient: Recipient, onSave: @escaping (Recipient) -> Void) {
        self.recipient = recipient
        self.onSave = onSave
        _firstName = State(initialValue: recipient.firstName)
        _lastName = State(initialValue: recipient.lastName)
        _bankName = State(initialValue: recipient.bankName)
        _accountNumber = State(initialValue: recipient.accountNumber)
        _phone = State(initialValue: recipient.phone ?? "")
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(GozColors.primaryLight)
                            .frame(width: 80, height: 80)
                        Text(String(firstName.prefix(1)) + String(lastName.prefix(1)))
                            .font(GozTypography.heading1())
                            .foregroundColor(GozColors.primaryPurple)
                    }
                    .padding(.top, 16)
                    
                    GozTextField(placeholder: "First Name", text: $firstName, icon: "person.fill")
                    GozTextField(placeholder: "Last Name", text: $lastName, icon: "person.fill")
                    
                    // Bank selector
                    Button { showBankPicker = true } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "building.columns.fill")
                                .foregroundColor(GozColors.primaryPurple)
                                .frame(width: 24)
                            Text(bankName)
                                .font(GozTypography.bodyMedium())
                                .foregroundColor(GozColors.dark)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(GozColors.grayLight)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .fill(GozColors.backgroundLight)
                        )
                    }
                    
                    GozTextField(placeholder: "Account Number", text: $accountNumber, icon: "creditcard.fill")
                    GozTextField(placeholder: "Phone (optional)", text: $phone, icon: "phone.fill")
                }
                .padding(.horizontal, 24)
            }
            .dismissKeyboardOnScroll()
            .keyboardDoneButton()
            .background(GozColors.white)
            .navigationTitle("Edit Recipient")
            .inlineNavigationBar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(GozColors.gray)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let updated = Recipient(
                            id: recipient.id,
                            firstName: firstName,
                            lastName: lastName,
                            bankName: bankName,
                            bankCode: recipient.bankCode,
                            accountNumber: accountNumber,
                            phone: phone.isEmpty ? nil : phone,
                            city: recipient.city,
                            isFavorite: recipient.isFavorite
                        )
                        onSave(updated)
                        dismiss()
                        #if canImport(UIKit)
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        #endif
                    }
                    .font(GozTypography.labelLarge())
                    .foregroundColor(GozColors.primaryPurple)
                    .disabled(firstName.isEmpty || lastName.isEmpty || bankName.isEmpty || accountNumber.isEmpty)
                }
            }
            .sheet(isPresented: $showBankPicker) {
                BankPickerView(selectedBank: $bankName)
            }
        }
    }
}

// MARK: - Bank Picker
struct BankPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedBank: String
    
    var body: some View {
        NavigationStack {
            List(EthiopianBank.sampleBanks) { bank in
                Button {
                    selectedBank = bank.name
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Image(bank.logoName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 36, height: 36)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(GozColors.border.opacity(0.3), lineWidth: 0.5)
                            )
                        Text(bank.name)
                            .font(GozTypography.bodyMedium())
                            .foregroundColor(GozColors.dark)
                        Spacer()
                        if selectedBank == bank.name {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GozColors.primaryPurple)
                        }
                    }
                }
            }
            .navigationTitle("Select Bank")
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

// MARK: - Sample Data
extension Recipient {
    static let sampleRecipients: [Recipient] = [
        Recipient(id: "1", firstName: "Abeba", lastName: "Mekonnen", bankName: "Commercial Bank of Ethiopia", bankCode: "cbe", accountNumber: "1000123456789", phone: "+251911234567", city: "Addis Ababa", isFavorite: true),
        Recipient(id: "2", firstName: "Yohannes", lastName: "Tadesse", bankName: "Awash Bank", bankCode: "awash", accountNumber: "0123456789012", phone: "+251922345678", city: "Addis Ababa", isFavorite: true),
        Recipient(id: "3", firstName: "Sara", lastName: "Bekele", bankName: "Dashen Bank", bankCode: "dashen", accountNumber: "2345678901234", phone: nil, city: "Hawassa", isFavorite: false),
        Recipient(id: "4", firstName: "Dawit", lastName: "Haile", bankName: "Bank of Abyssinia", bankCode: "abyssinia", accountNumber: "3456789012345", phone: "+251944567890", city: "Bahir Dar", isFavorite: true),
        Recipient(id: "5", firstName: "Tigist", lastName: "Alemu", bankName: "Wegagen Bank", bankCode: "wegagen", accountNumber: "4567890123456", phone: nil, city: "Dire Dawa", isFavorite: false),
        Recipient(id: "6", firstName: "Mulugeta", lastName: "Gebre", bankName: "Zemen Bank", bankCode: "zemen", accountNumber: "5678901234567", phone: "+251966789012", city: "Adama", isFavorite: false),
    ]
}

#Preview {
    RecipientsView()
}
