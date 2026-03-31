//
//  PaymentService.swift
//  GozPay
//
//  Stripe payment processing integration
//

import Foundation
#if canImport(PassKit)
import PassKit
#endif

// MARK: - Payment Service
@Observable
class PaymentService {
    static let shared = PaymentService()
    
    var paymentMethods: [PaymentMethodResponse] = []
    var isLoading = false
    var error: String?
    
    private let client = APIClient.shared
    
    // Stripe publishable key (configured per environment)
    private let stripePublishableKey: String = {
        #if DEBUG
        return "pk_test_your_stripe_test_key"
        #else
        return "pk_live_your_stripe_live_key"
        #endif
    }()
    
    // MARK: - Fetch Payment Methods
    func fetchPaymentMethods() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let response: APIResponse<[PaymentMethodResponse]> = try await client.request(
                endpoint: PaymentAPI.methods
            )
            paymentMethods = response.data ?? []
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    // MARK: - Create Payment Intent
    func createPaymentIntent(amount: Double, currency: String, transferId: String) async throws -> PaymentIntentResponse {
        let request = PaymentIntentRequest(
            amount: amount,
            currency: currency,
            transferId: transferId
        )
        
        let response: APIResponse<PaymentIntentResponse> = try await client.request(
            endpoint: PaymentAPI.createIntent,
            method: .post,
            body: request
        )
        
        guard let intent = response.data else {
            throw APIError.invalidResponse
        }
        return intent
    }
    
    // MARK: - Create Setup Intent (for saving cards)
    func createSetupIntent() async throws -> SetupIntentResponse {
        let response: APIResponse<SetupIntentResponse> = try await client.request(
            endpoint: PaymentAPI.setupIntent,
            method: .post
        )
        
        guard let intent = response.data else {
            throw APIError.invalidResponse
        }
        return intent
    }
    
    // MARK: - Confirm Payment
    func confirmPayment(paymentIntentId: String, paymentMethodId: String) async throws {
        struct ConfirmRequest: Encodable {
            let paymentIntentId: String
            let paymentMethodId: String
        }
        
        let request = ConfirmRequest(
            paymentIntentId: paymentIntentId,
            paymentMethodId: paymentMethodId
        )
        
        let _: APIResponse<EmptyResponse> = try await client.request(
            endpoint: PaymentAPI.confirm,
            method: .post,
            body: request
        )
    }
    
    // MARK: - Process Transfer Payment
    /// Full flow: create intent → present payment sheet → confirm
    func processTransferPayment(
        amount: Double,
        currency: String,
        transferId: String,
        paymentMethodId: String?
    ) async throws -> Bool {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            // 1. Create payment intent on server
            let intent = try await createPaymentIntent(
                amount: amount,
                currency: currency,
                transferId: transferId
            )
            
            // 2. If we have a saved payment method, confirm directly
            if let paymentMethodId {
                try await confirmPayment(
                    paymentIntentId: intent.paymentIntentId,
                    paymentMethodId: paymentMethodId
                )
                return true
            }
            
            // 3. Otherwise, the client secret is used by Stripe SDK
            // to present a payment sheet (handled in the view layer)
            // Store the client secret for the payment sheet
            _pendingClientSecret = intent.clientSecret
            return false
            
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // Pending client secret for Stripe payment sheet
    private var _pendingClientSecret: String?
    var pendingClientSecret: String? {
        return _pendingClientSecret
    }
    
    func clearPendingPayment() {
        _pendingClientSecret = nil
    }
    
    // MARK: - Delete Payment Method
    func deletePaymentMethod(id: String) async throws {
        struct DeleteRequest: Encodable { let methodId: String }
        let _: APIResponse<EmptyResponse> = try await client.request(
            endpoint: "\(PaymentAPI.methods)/\(id)",
            method: .delete
        )
        paymentMethods.removeAll { $0.id == id }
    }
    
    // MARK: - Apple Pay Support
    #if canImport(PassKit)
    var canMakeApplePayPayments: Bool {
        PKPaymentAuthorizationController.canMakePayments(
            usingNetworks: [.visa, .masterCard, .amex, .discover]
        )
    }
    #endif
}

// MARK: - Payment Method Display Helpers
extension PaymentMethodResponse {
    var displayName: String {
        if let brand, let last4 {
            return "\(brand.capitalized) ****\(last4)"
        }
        if let bankName {
            return bankName
        }
        return type.capitalized
    }
    
    var iconName: String {
        switch brand?.lowercased() {
        case "visa": return "creditcard.fill"
        case "mastercard": return "creditcard.fill"
        case "amex": return "creditcard.fill"
        default:
            if type == "bank_account" {
                return "building.columns.fill"
            }
            return "creditcard.fill"
        }
    }
}
