//
//  SocialAuthService.swift
//  GozPay
//
//  Handles Sign in with Apple and Google social authentication flows.
//  Google Sign-In SDK is stubbed (demo mode) until backend is ready.
//

import AuthenticationServices
import Foundation

@Observable
class SocialAuthService: NSObject {
    static let shared = SocialAuthService()
    
    private var appleSignInContinuation: CheckedContinuation<SocialCredential, Error>?
    
    // MARK: - Sign in with Apple
    
    func signInWithApple() async throws -> SocialCredential {
        try await withCheckedThrowingContinuation { continuation in
            self.appleSignInContinuation = continuation
            
            let provider = ASAuthorizationAppleIDProvider()
            let request = provider.createRequest()
            request.requestedScopes = [.fullName, .email]
            
            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            controller.performRequests()
        }
    }
    
    // MARK: - Sign in with Google (stub)
    
    /// Stub implementation — returns a demo credential.
    /// Replace with real Google Sign-In SDK when backend is integrated.
    func signInWithGoogle() async throws -> SocialCredential {
        // Simulate a brief delay like a real OAuth flow
        try await Task.sleep(nanoseconds: 600_000_000)
        
        return SocialCredential(
            provider: .google,
            idToken: "google-demo-token-\(UUID().uuidString)",
            accessToken: "google-access-demo",
            fullName: "Demo User",
            email: "demo@gmail.com"
        )
    }
}

// MARK: - ASAuthorizationControllerDelegate

extension SocialAuthService: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let identityTokenData = appleIDCredential.identityToken,
              let idToken = String(data: identityTokenData, encoding: .utf8) else {
            appleSignInContinuation?.resume(throwing: SocialAuthError.missingToken)
            appleSignInContinuation = nil
            return
        }
        
        let fullName: String? = {
            guard let nameComponents = appleIDCredential.fullName else { return nil }
            let formatter = PersonNameComponentsFormatter()
            let name = formatter.string(from: nameComponents)
            return name.isEmpty ? nil : name
        }()
        
        let credential = SocialCredential(
            provider: .apple,
            idToken: idToken,
            accessToken: nil,
            fullName: fullName,
            email: appleIDCredential.email
        )
        
        appleSignInContinuation?.resume(returning: credential)
        appleSignInContinuation = nil
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        appleSignInContinuation?.resume(throwing: error)
        appleSignInContinuation = nil
    }
}

// MARK: - Errors

enum SocialAuthError: LocalizedError {
    case missingToken
    case cancelled
    
    var errorDescription: String? {
        switch self {
        case .missingToken: return "Could not retrieve authentication token."
        case .cancelled: return "Sign in was cancelled."
        }
    }
}
