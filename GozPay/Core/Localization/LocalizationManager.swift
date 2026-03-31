//
//  LocalizationManager.swift
//  GozPay
//
//  Manages app language preferences with English fallback support
//

import SwiftUI

// MARK: - Supported Languages
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case amharic = "am"
    case oromifa = "om"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .amharic: return "Amharic"
        case .oromifa: return "Oromifa"
        }
    }
    
    var nativeName: String {
        switch self {
        case .english: return "English"
        case .amharic: return "አማርኛ"
        case .oromifa: return "Afaan Oromoo"
        }
    }
    
    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .amharic: return "🇪🇹"
        case .oromifa: return "🇪🇹"
        }
    }
    
    /// Asset catalog image name for this language's flag
    var flagAsset: String {
        switch self {
        case .english: return "flag_us"
        case .amharic: return "flag_et"
        case .oromifa: return "flag_et"
        }
    }

    var localeIdentifier: String {
        switch self {
        case .english: return "en"
        case .amharic: return "am-ET"
        case .oromifa: return "om-ET"
        }
    }

    var bundleCandidates: [String] {
        var candidates = [localeIdentifier, rawValue]
        if self != .english {
            candidates.append(contentsOf: [AppLanguage.english.localeIdentifier, AppLanguage.english.rawValue])
        }
        return candidates
    }
}

// MARK: - Localization Manager
@Observable
class LocalizationManager {
    static let shared = LocalizationManager()
    private static let languageKey = "AppLanguage"
    
    var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: Self.languageKey)
            UserDefaults.standard.set(
                [currentLanguage.localeIdentifier, currentLanguage.rawValue, AppLanguage.english.rawValue],
                forKey: "AppleLanguages"
            )
        }
    }
    
    init() {
        let saved = UserDefaults.standard.string(forKey: Self.languageKey) ?? AppLanguage.english.rawValue
        self.currentLanguage = AppLanguage(rawValue: saved) ?? .english
    }
    
    func setLanguage(_ language: AppLanguage) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentLanguage = language
        }
    }

    var locale: Locale {
        Locale(identifier: currentLanguage.localeIdentifier)
    }

    func localizedString(for key: String) -> String {
        for candidate in currentLanguage.bundleCandidates {
            guard let path = Bundle.main.path(forResource: candidate, ofType: "lproj"),
                  let bundle = Bundle(path: path) else {
                continue
            }

            let value = NSLocalizedString(key, bundle: bundle, comment: "")
            if value != key {
                return value
            }
        }

        guard let englishPath = Bundle.main.path(forResource: AppLanguage.english.rawValue, ofType: "lproj"),
              let englishBundle = Bundle(path: englishPath) else {
            return key
        }

        return NSLocalizedString(key, bundle: englishBundle, value: key, comment: "")
    }
}

// MARK: - Localized Strings
enum L10n {
    // MARK: - Common
    static var appName: String { "AirX".localized }
    static var done: String { "done".localized }
    static var cancel: String { "cancel".localized }
    static var ok: String { "ok".localized }
    static var error: String { "error".localized }
    static var loading: String { "loading".localized }
    static var retry: String { "retry".localized }
    static var save: String { "save".localized }
    static var back: String { "back".localized }
    static var continueBtn: String { "continue".localized }
    static var yes: String { "yes".localized }
    
    // MARK: - Auth
    static var signIn: String { "sign_in".localized }
    static var signUp: String { "sign_up".localized }
    static var signOut: String { "sign_out".localized }
    static var welcomeBack: String { "welcome_back".localized }
    static var email: String { "email".localized }
    static var password: String { "password".localized }
    static var forgotPassword: String { "forgot_password".localized }
    static var createAccount: String { "create_account".localized }
    static var dontHaveAccount: String { "dont_have_account".localized }
    static var or: String { "or".localized }
    static var signInWith: String { "sign_in_with".localized }
    static var stepOf: String { "step_of".localized }
    static var firstName: String { "first_name".localized }
    static var lastName: String { "last_name".localized }
    static var emailAddress: String { "email_address".localized }
    static var phoneNumber: String { "phone_number".localized }
    static var selectYourCountry: String { "select_your_country".localized }
    static var secureYourAccount: String { "secure_your_account".localized }
    static var secureYourAccountDesc: String { "secure_your_account_desc".localized }
    static var confirmPassword: String { "confirm_password".localized }
    static var passwordsDontMatch: String { "passwords_dont_match".localized }
    static var legalCompliance: String { "legal_compliance".localized }
    static var requiredForCompliance: String { "required_for_compliance".localized }
    static var termsAgreement: String { "terms_agreement".localized }
    static var privacyAgreement: String { "privacy_agreement".localized }
    static var identityNotice: String { "identity_notice".localized }
    static var signUpFailed: String { "sign_up_failed".localized }
    static var createAccountTitle: String { "create_account_title".localized }
    static var personalInformationDesc: String { "personal_information_desc".localized }
    
    // MARK: - Home
    static var welcomeBackUser: String { "welcome_back_user".localized }
    static var bestRateToday: String { "best_rate_today".localized }
    static var sendMoneyNow: String { "send_money_now".localized }
    static var quickActions: String { "quick_actions".localized }
    static var send: String { "send".localized }
    static var rates: String { "rates".localized }
    static var recipients: String { "recipients".localized }
    static var history: String { "history".localized }
    static var recentTransfers: String { "recent_transfers".localized }
    static var seeAll: String { "see_all".localized }
    static var live: String { "live".localized }
    static var referEarn: String { "refer_earn".localized }
    static var referralPromo: String { "referral_promo".localized }
    
    // MARK: - Transfer
    static var sendMoney: String { "send_money".localized }
    static var youSend: String { "you_send".localized }
    static var recipientGets: String { "recipient_gets".localized }
    static var transferFee: String { "transfer_fee".localized }
    static var exchangeRate: String { "exchange_rate".localized }
    static var totalCharged: String { "total_charged".localized }
    static var confirmSend: String { "confirm_send".localized }
    static var transferInitiated: String { "transfer_initiated".localized }
    static var referenceNumber: String { "reference_number".localized }
    
    // MARK: - Exchange Rates
    static var exchangeRates: String { "exchange_rates".localized }
    static var liveRates: String { "live_rates".localized }
    static var bestRate: String { "best_rate".localized }
    static var banks: String { "banks".localized }
    
    // MARK: - KYC
    static var identityVerification: String { "identity_verification".localized }
    static var completeVerification: String { "complete_verification".localized }
    static var verifyIdentity: String { "verify_identity".localized }
    static var documentType: String { "document_type".localized }
    static var passport: String { "passport".localized }
    static var nationalId: String { "national_id".localized }
    static var drivingLicense: String { "driving_license".localized }
    
    // MARK: - Profile
    static var profile: String { "profile".localized }
    static var settings: String { "settings".localized }
    static var account: String { "account".localized }
    static var language: String { "language".localized }
    static var security: String { "security".localized }
    static var notifications: String { "notifications".localized }
    static var about: String { "about".localized }
    static var support: String { "support".localized }
    static var profileTitle: String { "profile_title".localized }
    static var poweredByGoozam: String { "powered_by_goozam".localized }
    static var signOutConfirm: String { "sign_out_confirm".localized }
    static var memberSince: String { "member_since".localized }
    static var transfers: String { "transfers".localized }
    static var notificationsOn: String { "notifications_on".localized }
    static var paymentMethods: String { "payment_methods".localized }
    static var twoCards: String { "two_cards".localized }
    static var transferLimits: String { "transfer_limits".localized }
    static var dailyLimitShort: String { "daily_limit_short".localized }
    static var personalInformation: String { "personal_information".localized }
    static var countryCurrency: String { "country_currency".localized }
    static var biometricLogin: String { "biometric_login".localized }
    static var twoFactorAuth: String { "two_factor_auth".localized }
    static var activeSessions: String { "active_sessions".localized }
    static var termsOfService: String { "terms_of_service".localized }
    static var privacyPolicy: String { "privacy_policy".localized }
    static var amlPolicy: String { "aml_policy".localized }
    static var regulatoryLicenses: String { "regulatory_licenses".localized }
    static var ofacCompliance: String { "ofac_compliance".localized }
    static var helpCenter: String { "help_center".localized }
    static var chatSupport: String { "chat_support".localized }
    static var rateUs: String { "rate_us".localized }
    static var referFriend: String { "refer_friend".localized }
    static var verify: String { "verify".localized }
    static var changePassword: String { "change_password".localized }
    
    // MARK: - Onboarding
    static var sendMoneyHome: String { "send_money_home".localized }
    static var sendMoneyHomeDesc: String { "send_money_home_desc".localized }
    static var bestExchangeRates: String { "best_exchange_rates".localized }
    static var bestExchangeRatesDesc: String { "best_exchange_rates_desc".localized }
    static var safeCompliant: String { "safe_compliant".localized }
    static var safeCompliantDesc: String { "safe_compliant_desc".localized }
    static var instantDelivery: String { "instant_delivery".localized }
    static var instantDeliveryDesc: String { "instant_delivery_desc".localized }
    static var skip: String { "skip".localized }
    static var getStarted: String { "get_started".localized }
}

// MARK: - String Extension
extension String {
    var localized: String {
        LocalizationManager.shared.localizedString(for: self)
    }
    
    func localized(with arguments: CVarArg...) -> String {
        String(format: self.localized, arguments: arguments)
    }
}
