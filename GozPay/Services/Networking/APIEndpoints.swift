//
//  APIEndpoints.swift
//  GozPay
//
//  API endpoint definitions and request/response models
//

import Foundation

// MARK: - Auth Endpoints
enum AuthAPI {
    static let signIn = "/auth/signin"
    static let signUp = "/auth/signup"
    static let signOut = "/auth/signout"
    static let refresh = "/auth/refresh"
    static let forgotPassword = "/auth/forgot-password"
    static let resetPassword = "/auth/reset-password"
    static let verifyEmail = "/auth/verify-email"
    static let verifyPhone = "/auth/verify-phone"
    static let socialSignIn = "/auth/social"
}

// MARK: - Auth Request/Response Models
struct SignInRequest: Encodable {
    let email: String
    let password: String
    let deviceId: String?
}

struct SignUpRequest: Encodable {
    let firstName: String
    let lastName: String
    let email: String
    let phone: String
    let password: String
    let country: String
    let agreedToTerms: Bool
    let agreedToPrivacy: Bool
}

struct AuthTokenResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let user: GozUser
}

struct ForgotPasswordRequest: Encodable {
    let email: String
}

struct OTPVerificationRequest: Encodable {
    let code: String
    let email: String?
    let phone: String?
}

struct ResetPasswordRequest: Encodable {
    let token: String
    let newPassword: String
}

struct SocialSignInRequest: Encodable {
    let provider: String
    let idToken: String
    let accessToken: String?
    let fullName: String?
    let email: String?
}

struct MessageResponse: Decodable {
    let message: String
}

// MARK: - User Endpoints
enum UserAPI {
    static let profile = "/user/profile"
    static let updateProfile = "/user/profile"
    static let devices = "/user/devices"
    static let registerDevice = "/user/devices"
}

struct UpdateProfileRequest: Encodable {
    let firstName: String?
    let lastName: String?
    let phone: String?
    let country: String?
}

struct RegisterDeviceRequest: Encodable {
    let deviceToken: String
    let platform: String
    let deviceId: String
}

// MARK: - Exchange Rate Endpoints
enum RatesAPI {
    static let current = "/rates/current"
    static let history = "/rates/history"
    static let bestRate = "/rates/best"
}

struct ExchangeRateResponse: Decodable {
    let bankId: String
    let bankName: String
    let shortName: String
    let swiftCode: String
    let buyRate: Double
    let sellRate: Double
    let baseCurrency: String
    let targetCurrency: String
    let lastUpdated: Date
}

struct ExchangeRatesListResponse: Decodable {
    let rates: [ExchangeRateResponse]
    let baseCurrency: String
    let timestamp: Date
}

struct RateHistoryResponse: Decodable {
    let bankId: String
    let history: [RatePoint]
}

struct RatePoint: Decodable {
    let rate: Double
    let timestamp: Date
}

// MARK: - Transfer Endpoints
enum TransferAPI {
    static let create = "/transfers"
    static let list = "/transfers"
    static func detail(id: String) -> String { "/transfers/\(id)" }
    static func cancel(id: String) -> String { "/transfers/\(id)/cancel" }
    static let estimate = "/transfers/estimate"
    static let limits = "/transfers/limits"
}

struct CreateTransferRequest: Encodable {
    let sendAmount: Double
    let sendCurrency: String
    let recipientBankId: String
    let recipientName: String
    let recipientAccountNumber: String
    let recipientPhone: String?
    let purpose: String
    let paymentMethodId: String?
}

struct TransferEstimateRequest: Encodable {
    let sendAmount: Double
    let sendCurrency: String
    let recipientBankId: String
}

struct TransferEstimateResponse: Decodable {
    let sendAmount: Double
    let sendCurrency: String
    let receiveAmount: Double
    let receiveCurrency: String
    let exchangeRate: Double
    let fee: Double
    let totalCost: Double
    let deliveryEstimate: String
}

struct TransferResponse: Decodable {
    let id: String
    let referenceNumber: String
    let status: String
    let sendAmount: Double
    let sendCurrency: String
    let receiveAmount: Double
    let receiveCurrency: String
    let exchangeRate: Double
    let fee: Double
    let recipientName: String
    let recipientBank: String
    let recipientAccount: String
    let purpose: String
    let createdAt: Date
    let estimatedDelivery: String?
}

struct TransferLimitsResponse: Decodable {
    let dailyLimit: Double
    let monthlyLimit: Double
    let dailyUsed: Double
    let monthlyUsed: Double
    let perTransactionLimit: Double
    let currency: String
}

// MARK: - Recipient Endpoints
enum RecipientAPI {
    static let list = "/recipients"
    static let create = "/recipients"
    static func detail(id: String) -> String { "/recipients/\(id)" }
    static func delete(id: String) -> String { "/recipients/\(id)" }
    static func favorite(id: String) -> String { "/recipients/\(id)/favorite" }
}

struct CreateRecipientRequest: Encodable {
    let firstName: String
    let lastName: String
    let bankId: String
    let accountNumber: String
    let phone: String?
    let city: String?
}

// MARK: - KYC Endpoints
enum KYCAPI {
    static let status = "/kyc/status"
    static let uploadDocument = "/kyc/documents"
    static let submitVerification = "/kyc/submit"
}

struct KYCStatusResponse: Decodable {
    let status: String
    let documentsRequired: [String]
    let documentsSubmitted: [KYCDocument]
    let rejectionReason: String?
}

struct KYCDocument: Decodable {
    let id: String
    let type: String
    let status: String
    let uploadedAt: Date
}

struct KYCSubmitRequest: Encodable {
    let documentFrontId: String
    let documentBackId: String?
    let selfieId: String
    let documentType: String
}

// MARK: - Payment Method Endpoints
enum PaymentAPI {
    static let methods = "/payment-methods"
    static let createIntent = "/payments/intent"
    static let confirm = "/payments/confirm"
    static let setupIntent = "/payments/setup-intent"
}

struct PaymentIntentRequest: Encodable {
    let amount: Double
    let currency: String
    let transferId: String
}

struct PaymentIntentResponse: Decodable {
    let clientSecret: String
    let paymentIntentId: String
    let amount: Int
    let currency: String
}

struct SetupIntentResponse: Decodable {
    let clientSecret: String
    let setupIntentId: String
}

struct PaymentMethodResponse: Decodable {
    let id: String
    let type: String
    let last4: String?
    let brand: String?
    let expiryMonth: Int?
    let expiryYear: Int?
    let bankName: String?
    let isDefault: Bool
}

// MARK: - Notification Endpoints
enum NotificationAPI {
    static let list = "/notifications"
    static let markRead = "/notifications/read"
    static let settings = "/notifications/settings"
}

struct NotificationItem: Decodable, Identifiable {
    let id: String
    let title: String
    let body: String
    let type: String
    let referenceId: String?
    let isRead: Bool
    let createdAt: Date
}

struct NotificationSettingsRequest: Encodable {
    let transferUpdates: Bool
    let promotions: Bool
    let security: Bool
    let rateAlerts: Bool
}

// MARK: - Admin Endpoints
// These endpoints are protected by role-based auth (admin, compliance_officer, support).
// The same backend serves both the iOS app and a future admin web dashboard.

enum AdminAPI {
    // Dashboard
    static let dashboard = "/admin/dashboard"
    
    // User management
    static let users = "/admin/users"
    static func user(id: String) -> String { "/admin/users/\(id)" }
    static func suspendUser(id: String) -> String { "/admin/users/\(id)/suspend" }
    static func reactivateUser(id: String) -> String { "/admin/users/\(id)/reactivate" }
    static func userRiskTier(id: String) -> String { "/admin/users/\(id)/risk-tier" }
    
    // KYC review
    static let pendingKYC = "/admin/kyc/pending"
    static func reviewKYC(userId: String) -> String { "/admin/kyc/\(userId)/review" }
    
    // Transaction management
    static let transactions = "/admin/transactions"
    static func transaction(id: String) -> String { "/admin/transactions/\(id)" }
    static func holdTransaction(id: String) -> String { "/admin/transactions/\(id)/hold" }
    static func releaseTransaction(id: String) -> String { "/admin/transactions/\(id)/release" }
    static func refundTransaction(id: String) -> String { "/admin/transactions/\(id)/refund" }
    static let flaggedTransactions = "/admin/transactions/flagged"
    
    // Compliance
    static let complianceQueue = "/admin/compliance/queue"
    static func complianceReview(transactionId: String) -> String { "/admin/compliance/\(transactionId)/review" }
    static let sanctionsScreen = "/admin/compliance/screen"
    
    // Corridors & fees
    static let corridors = "/admin/corridors"
    static func corridor(id: String) -> String { "/admin/corridors/\(id)" }
    static func corridorFees(id: String) -> String { "/admin/corridors/\(id)/fees" }
    
    // Rate management
    static let rateMargins = "/admin/rates/margins"
    static func rateMargin(corridorId: String) -> String { "/admin/rates/margins/\(corridorId)" }
    
    // Payout partners
    static let partners = "/admin/partners"
    static func partner(id: String) -> String { "/admin/partners/\(id)" }
    static func partnerHealth(id: String) -> String { "/admin/partners/\(id)/health" }
    
    // Audit log
    static let auditLog = "/admin/audit"
    
    // Reports
    static let reportVolume = "/admin/reports/volume"
    static let reportRevenue = "/admin/reports/revenue"
    static let reportCompliance = "/admin/reports/compliance"
}

// MARK: - Admin Request Models

struct AdminUserListQuery: Encodable {
    var page: Int = 1
    var pageSize: Int = 20
    var search: String?
    var kycStatus: String?
    var accountStatus: String?
    var riskTier: String?
    var sortBy: String?         // "created_at", "last_login", "volume"
    var sortOrder: String?      // "asc", "desc"
}

struct SuspendUserRequest: Encodable {
    let reason: String
    let duration: String?       // nil = indefinite, "7d", "30d", etc.
}

struct KYCReviewRequest: Encodable {
    let decision: String        // "approve" or "reject"
    let reason: String?
    let notes: String?
}

struct ComplianceReviewRequest: Encodable {
    let decision: String        // "clear", "flag", "escalate", "block"
    let notes: String
    let screeningOverride: String?  // "false_positive" if overriding sanctions hit
}

struct HoldTransactionRequest: Encodable {
    let reason: String
    let complianceFlag: String?
}

struct ReleaseTransactionRequest: Encodable {
    let notes: String
}

struct RefundTransactionRequest: Encodable {
    let reason: String
    let partialAmount: Double?  // nil = full refund
}

struct UpdateCorridorRequest: Encodable {
    var isActive: Bool?
    var marginPercent: Double?
    var estimatedDelivery: String?
    var payoutPartnerIds: [String]?
}

struct UpdateFeeRequest: Encodable {
    var flatFee: Double?
    var percentFee: Double?
    var minFee: Double?
    var maxFee: Double?
    var promoDiscount: Double?
    var promoExpiresAt: Date?
}

struct UpdateRiskTierRequest: Encodable {
    let riskTier: String
    let reason: String
}

struct SanctionsScreenRequest: Encodable {
    let fullName: String
    let dateOfBirth: String?
    let country: String?
}

struct SanctionsScreenResponse: Decodable {
    let isMatch: Bool
    let matchScore: Double?
    let matchedEntity: String?
    let listSource: String?     // "OFAC", "EU", "UN", etc.
}

struct AuditLogQuery: Encodable {
    var page: Int = 1
    var pageSize: Int = 50
    var eventType: String?
    var actorId: String?
    var targetId: String?
    var startDate: Date?
    var endDate: Date?
}

// MARK: - Admin Response Models

struct AdminUserResponse: Decodable {
    let user: GozUser
    let totalTransactions: Int
    let totalVolume: Double
    let lastTransactionAt: Date?
    let complianceFlags: [ComplianceFlag]?
}

struct VolumeReportResponse: Decodable {
    let period: String          // "daily", "weekly", "monthly"
    let corridorBreakdown: [CorridorVolume]
    let totalVolume: Double
    let totalTransactions: Int
    let totalFees: Double
}

struct CorridorVolume: Decodable {
    let corridorId: String
    let sendCurrency: String
    let volume: Double
    let transactionCount: Int
    let averageSize: Double
}

struct RevenueReportResponse: Decodable {
    let period: String
    let totalFees: Double
    let totalMarginRevenue: Double
    let corridorBreakdown: [CorridorRevenue]
}

struct CorridorRevenue: Decodable {
    let corridorId: String
    let feeRevenue: Double
    let marginRevenue: Double
    let transactionCount: Int
}
