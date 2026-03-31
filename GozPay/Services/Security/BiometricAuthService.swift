//
//  BiometricAuthService.swift
//  GozPay
//
//  Real biometric authentication using LocalAuthentication
//

import Foundation
import LocalAuthentication

@Observable
final class BiometricAuthService {
    static let shared = BiometricAuthService()
    
    private(set) var biometricType: BiometricType = .none
    private(set) var isAvailable = false
    
    enum BiometricType {
        case none, touchID, faceID, opticID
        
        var displayName: String {
            switch self {
            case .none: return "Biometrics"
            case .touchID: return "Touch ID"
            case .faceID: return "Face ID"
            case .opticID: return "Optic ID"
            }
        }
        
        var iconName: String {
            switch self {
            case .none: return "lock.fill"
            case .touchID: return "touchid"
            case .faceID: return "faceid"
            case .opticID: return "opticid"
            }
        }
    }
    
    private init() {
        checkAvailability()
    }
    
    func checkAvailability() {
        let context = LAContext()
        var error: NSError?
        
        isAvailable = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        
        if isAvailable {
            switch context.biometryType {
            case .touchID:
                biometricType = .touchID
            case .faceID:
                biometricType = .faceID
            case .opticID:
                biometricType = .opticID
            default:
                biometricType = .none
            }
        } else {
            biometricType = .none
        }
    }
    
    /// Authenticate user with biometrics. Returns true if successful.
    func authenticate(reason: String = "Verify your identity to access AirX") async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Use PIN"
        
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return false
        }
        
        do {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
        } catch {
            return false
        }
    }
    
    var isEnabled: Bool {
        get { KeychainService.shared.isBiometricEnabled && isAvailable }
        set { KeychainService.shared.isBiometricEnabled = newValue }
    }
}
