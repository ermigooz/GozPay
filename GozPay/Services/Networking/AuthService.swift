//
//  AuthService.swift
//  GozPay
//
//  Handles authentication API calls
//

import Foundation
#if os(iOS)
import UIKit
#endif

@Observable
class AuthService {
    static let shared = AuthService()
    
    /// Set to true to use mock data instead of hitting the real API.
    /// Flip to false once you have a live backend.
    var useDemoMode = true
    
    var isLoading = false
    var error: String?
    
    private let client = APIClient.shared
    
    // MARK: - Sign In
    func signIn(email: String, password: String) async throws -> GozUser {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        if useDemoMode {
            // Simulate network delay
            try await Task.sleep(nanoseconds: 800_000_000)
            return demoUser(email: email)
        }
        
        let deviceId = await getDeviceId()
        let request = SignInRequest(email: email, password: password, deviceId: deviceId)
        
        do {
            let response: APIResponse<AuthTokenResponse> = try await client.request(
                endpoint: AuthAPI.signIn,
                method: .post,
                body: request,
                requiresAuth: false
            )
            
            guard let authData = response.data else {
                throw APIError.invalidResponse
            }
            
            // Store tokens
            await TokenStorage.shared.store(
                accessToken: authData.accessToken,
                refreshToken: authData.refreshToken
            )
            
            return authData.user
        } catch let apiError as APIError {
            error = apiError.errorDescription
            throw apiError
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Sign Up
    func signUp(
        firstName: String,
        lastName: String,
        email: String,
        phone: String,
        password: String,
        country: String
    ) async throws -> GozUser {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        if useDemoMode {
            try await Task.sleep(nanoseconds: 800_000_000)
            return GozUser(
                id: UUID().uuidString,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                country: country,
                profileImageURL: nil,
                kycStatus: .notStarted,
                isVerified: false,
                createdAt: Date()
            )
        }
        
        let request = SignUpRequest(
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            password: password,
            country: country,
            agreedToTerms: true,
            agreedToPrivacy: true
        )
        
        do {
            let response: APIResponse<AuthTokenResponse> = try await client.request(
                endpoint: AuthAPI.signUp,
                method: .post,
                body: request,
                requiresAuth: false
            )
            
            guard let authData = response.data else {
                throw APIError.invalidResponse
            }
            
            await TokenStorage.shared.store(
                accessToken: authData.accessToken,
                refreshToken: authData.refreshToken
            )
            
            return authData.user
        } catch let apiError as APIError {
            error = apiError.errorDescription
            throw apiError
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Demo Helper
    private func demoUser(email: String) -> GozUser {
        GozUser(
            id: "demo-001",
            firstName: "Abebe",
            lastName: "Kebede",
            email: email,
            phone: "+12025551234",
            country: "US",
            profileImageURL: nil,
            kycStatus: .verified,
            isVerified: true,
            createdAt: Date()
        )
    }
    
    // MARK: - Social Sign In
    func signInWithSocial(credential: SocialCredential) async throws -> GozUser {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        if useDemoMode {
            try await Task.sleep(nanoseconds: 800_000_000)
            return GozUser(
                id: "demo-social-001",
                firstName: credential.fullName?.components(separatedBy: " ").first ?? "Demo",
                lastName: credential.fullName?.components(separatedBy: " ").dropFirst().joined(separator: " ") ?? "User",
                email: credential.email ?? "demo@airx.app",
                phone: "+12025551234",
                country: "US",
                profileImageURL: nil,
                kycStatus: .verified,
                isVerified: true,
                createdAt: Date(),
                authProvider: credential.provider
            )
        }
        
        let request = SocialSignInRequest(
            provider: credential.provider.rawValue,
            idToken: credential.idToken,
            accessToken: credential.accessToken,
            fullName: credential.fullName,
            email: credential.email
        )
        
        do {
            let response: APIResponse<AuthTokenResponse> = try await client.request(
                endpoint: AuthAPI.socialSignIn,
                method: .post,
                body: request,
                requiresAuth: false
            )
            
            guard let authData = response.data else {
                throw APIError.invalidResponse
            }
            
            await TokenStorage.shared.store(
                accessToken: authData.accessToken,
                refreshToken: authData.refreshToken
            )
            
            return authData.user
        } catch let apiError as APIError {
            error = apiError.errorDescription
            throw apiError
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Sign Out
    func signOut() async {
        do {
            let _: APIResponse<EmptyResponse> = try await client.request(
                endpoint: AuthAPI.signOut,
                method: .post
            )
        } catch {
            // Sign out locally even if server call fails
        }
        await TokenStorage.shared.clear()
    }
    
    // MARK: - Forgot Password
    func forgotPassword(email: String) async throws {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        let request = ForgotPasswordRequest(email: email)
        let _: APIResponse<MessageResponse> = try await client.request(
            endpoint: AuthAPI.forgotPassword,
            method: .post,
            body: request,
            requiresAuth: false
        )
    }

    // MARK: - OTP Verification
    func verifyOTP(code: String, destination: String, isEmail: Bool) async throws {
        isLoading = true
        error = nil
        defer { isLoading = false }

        if useDemoMode {
            try await Task.sleep(nanoseconds: 600_000_000)
            guard code.count == 6, code.allSatisfy({ $0.isNumber }) else {
                throw APIError.validationError("Enter the 6-digit code sent to you.")
            }
            return
        }

        let request = OTPVerificationRequest(
            code: code,
            email: isEmail ? destination : nil,
            phone: isEmail ? nil : destination
        )

        let endpoint = isEmail ? AuthAPI.verifyEmail : AuthAPI.verifyPhone

        do {
            let _: APIResponse<MessageResponse> = try await client.request(
                endpoint: endpoint,
                method: .post,
                body: request,
                requiresAuth: false
            )
        } catch let apiError as APIError {
            error = apiError.errorDescription
            throw apiError
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Fetch Profile
    func fetchProfile() async throws -> GozUser {
        let response: APIResponse<GozUser> = try await client.request(
            endpoint: UserAPI.profile
        )
        guard let user = response.data else {
            throw APIError.invalidResponse
        }
        return user
    }
    
    // MARK: - Register Device for Push
    func registerDevice(token: String) async throws {
        let request = RegisterDeviceRequest(
            deviceToken: token,
            platform: "ios",
            deviceId: await getDeviceId()
        )
        let _: APIResponse<EmptyResponse> = try await client.request(
            endpoint: UserAPI.registerDevice,
            method: .post,
            body: request
        )
    }
    
    // MARK: - Helpers
    private func getDeviceId() async -> String {
        #if os(iOS)
        return await UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        #else
        return ProcessInfo.processInfo.globallyUniqueString
        #endif
    }
}
