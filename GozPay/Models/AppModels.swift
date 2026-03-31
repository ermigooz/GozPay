//
//  AppModels.swift
//  GozPay
//
//  Core data models for GozPay
//

import Foundation
import SwiftUI

// MARK: - User
struct GozUser: Codable, Identifiable {
    let id: String
    var firstName: String
    var lastName: String
    var email: String
    var phone: String
    var country: String
    var profileImageURL: String?
    var kycStatus: KYCStatus
    var isVerified: Bool
    var createdAt: Date
    var role: UserRole?
    var riskTier: RiskTier?
    var accountStatus: AccountStatus?
    var lastLoginAt: Date?
    var authProvider: SocialAuthProvider?
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
    
    /// Whether this user has admin-level access
    var isAdmin: Bool {
        role == .admin || role == .superAdmin
    }
}

enum UserRole: String, Codable {
    case customer = "customer"
    case support = "support"
    case complianceOfficer = "compliance_officer"
    case admin = "admin"
    case superAdmin = "super_admin"
}

enum AccountStatus: String, Codable {
    case active = "active"
    case suspended = "suspended"
    case frozen = "frozen"        // Compliance hold
    case closed = "closed"
    case pendingReview = "pending_review"
}

enum RiskTier: String, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case blocked = "blocked"
}

enum KYCStatus: String, Codable {
    case notStarted = "not_started"
    case pending = "pending"
    case verified = "verified"
    case rejected = "rejected"
}

// MARK: - Social Auth
enum SocialAuthProvider: String, Codable {
    case apple = "apple"
    case google = "google"
}

struct SocialCredential {
    let provider: SocialAuthProvider
    let idToken: String
    var accessToken: String?
    var fullName: String?
    var email: String?
}

// MARK: - Recipient
struct Recipient: Codable, Identifiable {
    let id: String
    var firstName: String
    var lastName: String
    var bankName: String
    var bankCode: String
    var accountNumber: String
    var phone: String?
    var city: String?
    var isFavorite: Bool
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
}

// MARK: - Ethiopian Banks
struct EthiopianBank: Identifiable, Equatable {
    let id: String
    let name: String
    let shortName: String
    let logoName: String
    let swiftCode: String
    var buyRate: Double // Bank's buying rate (USD to ETB)
    var sellRate: Double // Bank's selling rate (USD to ETB)
    var lastUpdated: Date
    
    static let sampleBanks: [EthiopianBank] = [
        EthiopianBank(id: "cbe", name: "Commercial Bank of Ethiopia", shortName: "CBE", logoName: "bank_cbe", swiftCode: "CBETETAA", buyRate: 127.45, sellRate: 130.12, lastUpdated: Date()),
        EthiopianBank(id: "dashen", name: "Dashen Bank", shortName: "Dashen", logoName: "bank_dashen", swiftCode: "DASHETAA", buyRate: 127.30, sellRate: 129.95, lastUpdated: Date()),
        EthiopianBank(id: "awash", name: "Awash Bank", shortName: "Awash", logoName: "bank_awash", swiftCode: "AWASETAA", buyRate: 127.50, sellRate: 130.20, lastUpdated: Date()),
        EthiopianBank(id: "abyssinia", name: "Bank of Abyssinia", shortName: "Abyssinia", logoName: "bank_abyssinia", swiftCode: "AABORETAA", buyRate: 127.35, sellRate: 130.00, lastUpdated: Date()),
        EthiopianBank(id: "wegagen", name: "Wegagen Bank", shortName: "Wegagen", logoName: "bank_wegagen", swiftCode: "WEGAETAA", buyRate: 127.40, sellRate: 130.05, lastUpdated: Date()),
        EthiopianBank(id: "united", name: "United Bank", shortName: "United", logoName: "bank_united", swiftCode: "ABORETAA", buyRate: 127.25, sellRate: 129.85, lastUpdated: Date()),
        EthiopianBank(id: "nib", name: "Nib International Bank", shortName: "NIB", logoName: "bank_nib", swiftCode: "NIBEETAA", buyRate: 127.38, sellRate: 130.10, lastUpdated: Date()),
        EthiopianBank(id: "coop", name: "Cooperative Bank of Oromia", shortName: "Coop Oromia", logoName: "bank_coop", swiftCode: "COORETAA", buyRate: 127.20, sellRate: 129.80, lastUpdated: Date()),
        EthiopianBank(id: "zemen", name: "Zemen Bank", shortName: "Zemen", logoName: "bank_zemen", swiftCode: "ZEMEETAA", buyRate: 127.55, sellRate: 130.25, lastUpdated: Date()),
        EthiopianBank(id: "bunna", name: "Bunna International Bank", shortName: "Bunna", logoName: "bank_bunna", swiftCode: "BUNAETAA", buyRate: 127.32, sellRate: 129.90, lastUpdated: Date()),
        EthiopianBank(id: "abay", name: "Abay Bank", shortName: "Abay", logoName: "bank_abay", swiftCode: "ABAYETAA", buyRate: 127.28, sellRate: 129.88, lastUpdated: Date()),
        EthiopianBank(id: "telebirr", name: "Telebirr (Ethio Telecom)", shortName: "Telebirr", logoName: "bank_telebirr", swiftCode: "", buyRate: 127.45, sellRate: 130.15, lastUpdated: Date())
    ]
}

// MARK: - Transaction
struct Transaction: Codable, Identifiable {
    let id: String
    var senderName: String
    var senderUserId: String?
    var recipientName: String
    var recipientBank: String
    var recipientAccount: String
    var sendAmount: Double
    var sendCurrency: String
    var receiveAmount: Double
    var receiveCurrency: String
    var exchangeRate: Double
    var fee: Double
    var totalAmount: Double
    var status: TransactionStatus
    var referenceNumber: String
    var createdAt: Date
    var completedAt: Date?
    var purpose: TransferPurpose
    
    // Compliance fields (populated by backend)
    var complianceStatus: ComplianceStatus?
    var riskScore: Int?               // 0-100, higher = riskier
    var screeningResult: ScreeningResult?
    var complianceFlags: [ComplianceFlag]?
    var reviewedBy: String?           // Admin user ID who reviewed
    var reviewedAt: Date?
    var reviewNotes: String?
    var payoutPartnerId: String?      // Which MTO partner handles the payout
    var payoutReference: String?      // Partner's reference number
    var corridorId: String?           // e.g. "US_ETB", "GB_ETB"
}

enum TransactionStatus: String, Codable {
    case initiated = "initiated"
    case pendingCompliance = "pending_compliance"
    case processing = "processing"
    case payoutInitiated = "payout_initiated"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    case refunded = "refunded"
    case held = "held"              // Manual compliance hold
    
    var displayName: String {
        switch self {
        case .initiated: return "Initiated"
        case .pendingCompliance: return "Under Review"
        case .processing: return "Processing"
        case .payoutInitiated: return "Payout Initiated"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .cancelled: return "Cancelled"
        case .refunded: return "Refunded"
        case .held: return "On Hold"
        }
    }
    
    /// Whether this status is terminal (no further state changes)
    var isFinal: Bool {
        switch self {
        case .completed, .failed, .cancelled, .refunded: return true
        default: return false
        }
    }
}

// MARK: - Compliance
enum ComplianceStatus: String, Codable {
    case pending = "pending"
    case cleared = "cleared"
    case flagged = "flagged"
    case escalated = "escalated"
    case blocked = "blocked"
}

enum ScreeningResult: String, Codable {
    case clear = "clear"
    case potentialMatch = "potential_match"
    case confirmed = "confirmed_match"
    case falsePositive = "false_positive"
}

enum ComplianceFlag: String, Codable {
    case highAmount = "high_amount"
    case frequentTransfers = "frequent_transfers"
    case newAccount = "new_account"
    case sanctionsHit = "sanctions_hit"
    case pep = "politically_exposed"
    case velocityBreach = "velocity_breach"
    case countryRisk = "country_risk"
    case manualHold = "manual_hold"
}

enum TransferPurpose: String, Codable, CaseIterable {
    case familySupport = "family_support"
    case education = "education"
    case medicalExpenses = "medical_expenses"
    case businessPayment = "business_payment"
    case investment = "investment"
    case giftDonation = "gift_donation"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .familySupport: return "Family Support"
        case .education: return "Education"
        case .medicalExpenses: return "Medical Expenses"
        case .businessPayment: return "Business Payment"
        case .investment: return "Investment"
        case .giftDonation: return "Gift / Donation"
        case .other: return "Other"
        }
    }
    
    var icon: String {
        switch self {
        case .familySupport: return "heart.fill"
        case .education: return "graduationcap.fill"
        case .medicalExpenses: return "cross.case.fill"
        case .businessPayment: return "briefcase.fill"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .giftDonation: return "gift.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}

// MARK: - Supported Sending Countries/Currencies
struct SendingCountry: Identifiable {
    let id: String
    let name: String
    let code: String
    let currencyCode: String
    let currencySymbol: String
    let flagEmoji: String
    let region: String
    
    /// Asset image name for the country flag
    var flagImageName: String {
        "flag_\(code.lowercased())"
    }
    
    /// Returns the asset image name for a given country code
    static func flagImageName(for code: String) -> String {
        "flag_\(code.lowercased())"
    }
    
    /// Returns a flag emoji for a two-letter country code (fallback if image not available)
    static func flag(for code: String) -> String {
        let base: UInt32 = 127397
        return String(code.uppercased().unicodeScalars.compactMap { UnicodeScalar(base + $0.value) }.map { Character($0) })
    }
    
    static let supportedCountries: [SendingCountry] = [
        SendingCountry(id: "us", name: "United States", code: "US", currencyCode: "USD", currencySymbol: "$", flagEmoji: flag(for: "US"), region: "North America"),
        SendingCountry(id: "ca", name: "Canada", code: "CA", currencyCode: "CAD", currencySymbol: "C$", flagEmoji: flag(for: "CA"), region: "North America"),
        SendingCountry(id: "gb", name: "United Kingdom", code: "GB", currencyCode: "GBP", currencySymbol: "£", flagEmoji: flag(for: "GB"), region: "Europe"),
        SendingCountry(id: "de", name: "Germany", code: "DE", currencyCode: "EUR", currencySymbol: "€", flagEmoji: flag(for: "DE"), region: "Europe"),
        SendingCountry(id: "se", name: "Sweden", code: "SE", currencyCode: "SEK", currencySymbol: "kr", flagEmoji: flag(for: "SE"), region: "Europe"),
        SendingCountry(id: "no", name: "Norway", code: "NO", currencyCode: "NOK", currencySymbol: "kr", flagEmoji: flag(for: "NO"), region: "Europe"),
        SendingCountry(id: "ae", name: "UAE", code: "AE", currencyCode: "AED", currencySymbol: "AED", flagEmoji: flag(for: "AE"), region: "Middle East"),
        SendingCountry(id: "sa", name: "Saudi Arabia", code: "SA", currencyCode: "SAR", currencySymbol: "SAR", flagEmoji: flag(for: "SA"), region: "Middle East"),
        SendingCountry(id: "il", name: "Israel", code: "IL", currencyCode: "ILS", currencySymbol: "₪", flagEmoji: flag(for: "IL"), region: "Middle East"),
        SendingCountry(id: "au", name: "Australia", code: "AU", currencyCode: "AUD", currencySymbol: "A$", flagEmoji: flag(for: "AU"), region: "Oceania"),
    ]
}

// MARK: - App State
enum AppState: Equatable {
    case splash
    case onboarding
    case authentication
    case main
}

// MARK: - Onboarding
struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let iconName: String
    let gradientColors: [Color]
}

// MARK: - Corridor Configuration
/// A transfer corridor (e.g. USD→ETB, GBP→ETB) with its fee and limit rules.
/// Managed by Goozam admin, consumed by both the app and admin dashboard.
struct Corridor: Codable, Identifiable {
    let id: String                  // e.g. "US_ETB"
    var sendCountry: String         // ISO code "US"
    var sendCurrency: String        // "USD"
    var receiveCountry: String      // "ET"
    var receiveCurrency: String     // "ETB"
    var isActive: Bool
    var feeStructure: FeeStructure
    var limits: CorridorLimits
    var marginPercent: Double       // Goozam's margin on top of mid-market rate
    var payoutPartnerIds: [String]  // Which MTO partners serve this corridor
    var estimatedDelivery: String   // "5-30 minutes"
    var complianceRules: CorridorComplianceRules?
}

struct FeeStructure: Codable {
    var flatFee: Double             // e.g. $2.99
    var percentFee: Double          // e.g. 0.5 (means 0.5%)
    var minFee: Double              // Minimum fee charged
    var maxFee: Double?             // Optional cap
    var promoDiscount: Double?      // Temporary discount (e.g. 0.0 = free, 0.5 = 50% off)
    var promoExpiresAt: Date?
    
    /// Calculate the fee for a given send amount
    func calculate(for amount: Double) -> Double {
        let calculated = max(flatFee + amount * (percentFee / 100), minFee)
        let capped = maxFee.map { min(calculated, $0) } ?? calculated
        if let discount = promoDiscount, let expires = promoExpiresAt, Date() < expires {
            return capped * (1.0 - discount)
        }
        return capped
    }
}

struct CorridorLimits: Codable {
    var perTransaction: Double      // Max per single transfer
    var dailyLimit: Double
    var monthlyLimit: Double
    var minSendAmount: Double       // e.g. $10
}

struct CorridorComplianceRules: Codable {
    var requiresKYC: Bool
    var kycThreshold: Double?       // Amount above which KYC is mandatory
    var requiresSourceOfFunds: Bool
    var sourceOfFundsThreshold: Double?
    var autoBlockAbove: Double?     // Auto-hold transfers above this
}

// MARK: - Payout Partners (MTOs)
/// Represents an MTO partner that handles the payout leg in Ethiopia.
struct PayoutPartner: Codable, Identifiable {
    let id: String                  // e.g. "flutterwave", "pawapay"
    var name: String
    var isActive: Bool
    var supportedBankIds: [String]  // Which Ethiopian banks they can pay out to
    var supportsMobileWallet: Bool  // Telebirr, M-Pesa, etc.
    var apiStatus: PartnerAPIStatus
    var avgPayoutSeconds: Int       // Average payout time
    var successRate: Double         // e.g. 0.98 = 98%
    var lastHealthCheck: Date?
}

enum PartnerAPIStatus: String, Codable {
    case healthy = "healthy"
    case degraded = "degraded"
    case down = "down"
    case maintenance = "maintenance"
}

// MARK: - Audit Trail
/// Every significant action is logged for compliance and debugging.
struct AuditEvent: Codable, Identifiable {
    let id: String
    var eventType: AuditEventType
    var actorId: String             // User or admin who performed the action
    var actorRole: UserRole
    var targetType: String          // "transaction", "user", "corridor", etc.
    var targetId: String
    var description: String
    var metadata: [String: String]? // Extra context (IP, device, etc.)
    var createdAt: Date
}

enum AuditEventType: String, Codable {
    // Transaction events
    case transferCreated = "transfer_created"
    case transferCompleted = "transfer_completed"
    case transferFailed = "transfer_failed"
    case transferCancelled = "transfer_cancelled"
    case transferRefunded = "transfer_refunded"
    case transferHeld = "transfer_held"
    case transferReleased = "transfer_released"
    
    // Compliance events
    case complianceCleared = "compliance_cleared"
    case complianceFlagged = "compliance_flagged"
    case complianceEscalated = "compliance_escalated"
    case sanctionsScreened = "sanctions_screened"
    
    // User events
    case userCreated = "user_created"
    case userSuspended = "user_suspended"
    case userReactivated = "user_reactivated"
    case kycApproved = "kyc_approved"
    case kycRejected = "kyc_rejected"
    case riskTierChanged = "risk_tier_changed"
    
    // Config events
    case corridorUpdated = "corridor_updated"
    case feeUpdated = "fee_updated"
    case rateMarginUpdated = "rate_margin_updated"
    case partnerStatusChanged = "partner_status_changed"
}

// MARK: - Dashboard Summary (for admin)
/// Aggregated stats returned by the admin API.
struct DashboardSummary: Codable {
    var totalTransactionsToday: Int
    var totalVolumeToday: Double
    var totalVolumeCurrency: String
    var totalFeesCollectedToday: Double
    var activeUsers: Int
    var pendingKYCCount: Int
    var flaggedTransactionCount: Int
    var heldTransactionCount: Int
    var partnerStatuses: [PayoutPartner]
    
    var periodComparison: PeriodComparison?
}

struct PeriodComparison: Codable {
    var previousPeriodVolume: Double
    var currentPeriodVolume: Double
    var previousPeriodCount: Int
    var currentPeriodCount: Int
    
    var volumeChangePercent: Double {
        guard previousPeriodVolume > 0 else { return 0 }
        return ((currentPeriodVolume - previousPeriodVolume) / previousPeriodVolume) * 100
    }
    
    var countChangePercent: Double {
        guard previousPeriodCount > 0 else { return 0 }
        return ((Double(currentPeriodCount) - Double(previousPeriodCount)) / Double(previousPeriodCount)) * 100
    }
}
