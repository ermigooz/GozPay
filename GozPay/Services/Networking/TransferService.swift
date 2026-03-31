//
//  TransferService.swift
//  GozPay
//
//  Handles money transfer API calls
//

import Foundation

@Observable
class TransferService {
    static let shared = TransferService()
    
    /// Set to true to use mock data instead of hitting the real API.
    var useDemoMode = true
    
    var transactions: [Transaction] = []
    var isLoading = false
    var error: String?
    var transferLimits: TransferLimitsResponse?
    
    private let client = APIClient.shared
    
    // MARK: - Get Transfer Estimate
    func getEstimate(
        sendAmount: Double,
        sendCurrency: String,
        recipientBankId: String
    ) async throws -> TransferEstimateResponse {
        if useDemoMode {
            // Return a local estimate based on sample bank data
            let bank = EthiopianBank.sampleBanks.first { $0.id == recipientBankId }
            let rate = bank?.sellRate ?? 130.0
            let fee = 4.99
            return TransferEstimateResponse(
                sendAmount: sendAmount,
                sendCurrency: sendCurrency,
                receiveAmount: sendAmount * rate,
                receiveCurrency: "ETB",
                exchangeRate: rate,
                fee: fee,
                totalCost: sendAmount + fee,
                deliveryEstimate: "5-30 minutes"
            )
        }
        
        let request = TransferEstimateRequest(
            sendAmount: sendAmount,
            sendCurrency: sendCurrency,
            recipientBankId: recipientBankId
        )
        
        let response: APIResponse<TransferEstimateResponse> = try await client.request(
            endpoint: TransferAPI.estimate,
            method: .post,
            body: request
        )
        
        guard let estimate = response.data else {
            throw APIError.invalidResponse
        }
        return estimate
    }
    
    // MARK: - Create Transfer
    func createTransfer(
        sendAmount: Double,
        sendCurrency: String,
        recipientBankId: String,
        recipientName: String,
        recipientAccountNumber: String,
        recipientPhone: String?,
        purpose: TransferPurpose,
        paymentMethodId: String?
    ) async throws -> TransferResponse {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        if useDemoMode {
            try await Task.sleep(nanoseconds: 1_200_000_000) // Simulate processing
            let bank = EthiopianBank.sampleBanks.first { $0.id == recipientBankId }
            let rate = bank?.sellRate ?? 130.0
            let fee = 4.99
            let refNumber = "GP-\(String(format: "%08d", Int.random(in: 10000000...99999999)))"
            return TransferResponse(
                id: UUID().uuidString,
                referenceNumber: refNumber,
                status: "initiated",
                sendAmount: sendAmount,
                sendCurrency: sendCurrency,
                receiveAmount: sendAmount * rate,
                receiveCurrency: "ETB",
                exchangeRate: rate,
                fee: fee,
                recipientName: recipientName,
                recipientBank: bank?.name ?? "Commercial Bank of Ethiopia",
                recipientAccount: recipientAccountNumber,
                purpose: purpose.rawValue,
                createdAt: Date(),
                estimatedDelivery: "5-30 minutes"
            )
        }
        
        let request = CreateTransferRequest(
            sendAmount: sendAmount,
            sendCurrency: sendCurrency,
            recipientBankId: recipientBankId,
            recipientName: recipientName,
            recipientAccountNumber: recipientAccountNumber,
            recipientPhone: recipientPhone,
            purpose: purpose.rawValue,
            paymentMethodId: paymentMethodId
        )
        
        do {
            let response: APIResponse<TransferResponse> = try await client.request(
                endpoint: TransferAPI.create,
                method: .post,
                body: request
            )
            
            guard let transfer = response.data else {
                throw APIError.invalidResponse
            }
            
            // Refresh transaction list
            await fetchTransactions()
            
            return transfer
        } catch let apiError as APIError {
            error = apiError.errorDescription
            throw apiError
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Fetch Transactions
    func fetchTransactions(page: Int = 1, status: String? = nil) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            var queryItems = [
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "page_size", value: "20")
            ]
            if let status {
                queryItems.append(URLQueryItem(name: "status", value: status))
            }
            
            let response: APIResponse<PaginatedResponse<Transaction>> = try await client.request(
                endpoint: TransferAPI.list,
                queryItems: queryItems
            )
            
            if let data = response.data {
                if page == 1 {
                    transactions = data.items
                } else {
                    transactions.append(contentsOf: data.items)
                }
            }
        } catch let apiError as APIError {
            error = apiError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    // MARK: - Get Transfer Detail
    func getTransferDetail(id: String) async throws -> TransferResponse {
        let response: APIResponse<TransferResponse> = try await client.request(
            endpoint: TransferAPI.detail(id: id)
        )
        guard let transfer = response.data else {
            throw APIError.invalidResponse
        }
        return transfer
    }
    
    // MARK: - Cancel Transfer
    func cancelTransfer(id: String) async throws {
        let _: APIResponse<TransferResponse> = try await client.request(
            endpoint: TransferAPI.cancel(id: id),
            method: .post
        )
        await fetchTransactions()
    }
    
    // MARK: - Fetch Transfer Limits
    func fetchLimits() async {
        do {
            let response: APIResponse<TransferLimitsResponse> = try await client.request(
                endpoint: TransferAPI.limits
            )
            transferLimits = response.data
        } catch {
            // Use defaults on failure
        }
    }
}
