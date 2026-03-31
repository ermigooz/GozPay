//
//  KYCService.swift
//  GozPay
//
//  KYC document upload and identity verification
//

import Foundation
import SwiftUI
#if canImport(VisionKit)
import VisionKit
#endif

// MARK: - KYC Document Types
enum KYCDocumentType: String, CaseIterable, Identifiable {
    case passport = "passport"
    case nationalId = "national_id"
    case drivingLicense = "driving_license"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .passport: return "Passport"
        case .nationalId: return "National ID Card"
        case .drivingLicense: return "Driving License"
        }
    }
    
    var icon: String {
        switch self {
        case .passport: return "book.closed.fill"
        case .nationalId: return "person.text.rectangle.fill"
        case .drivingLicense: return "car.fill"
        }
    }
    
    var requiresBackSide: Bool {
        switch self {
        case .passport: return false
        case .nationalId: return true
        case .drivingLicense: return true
        }
    }
}

// MARK: - KYC Verification Step
enum KYCStep: Int, CaseIterable {
    case selectDocument = 0
    case scanFront = 1
    case scanBack = 2
    case selfie = 3
    case review = 4
    
    var title: String {
        switch self {
        case .selectDocument: return "Document Type"
        case .scanFront: return "Front Side"
        case .scanBack: return "Back Side"
        case .selfie: return "Selfie"
        case .review: return "Review"
        }
    }
}

// MARK: - KYC Service
@Observable
class KYCService {
    static let shared = KYCService()
    
    var kycStatus: KYCStatus = .notStarted
    var selectedDocumentType: KYCDocumentType?
    var frontImageData: Data?
    var backImageData: Data?
    var selfieImageData: Data?
    var isLoading = false
    var error: String?
    var uploadProgress: Double = 0
    
    // Uploaded document IDs
    private var frontDocumentId: String?
    private var backDocumentId: String?
    private var selfieDocumentId: String?
    
    private let client = APIClient.shared
    
    // MARK: - Check KYC Status
    func checkStatus() async {
        do {
            let response: APIResponse<KYCStatusResponse> = try await client.request(
                endpoint: KYCAPI.status
            )
            if let data = response.data {
                kycStatus = KYCStatus(rawValue: data.status) ?? .notStarted
            }
        } catch {
            // Keep current status on error
        }
    }
    
    // MARK: - Upload Document
    func uploadDocument(imageData: Data, type: String, side: String) async throws -> String {
        isLoading = true
        error = nil
        defer { isLoading = false }
        
        do {
            let response = try await client.upload(
                endpoint: KYCAPI.uploadDocument,
                fileData: imageData,
                fileName: "\(type)_\(side).jpg",
                mimeType: "image/jpeg",
                additionalFields: [
                    "document_type": type,
                    "side": side
                ]
            )
            return response.id
        } catch {
            self.error = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Upload All Documents
    func uploadAllDocuments() async throws {
        guard let documentType = selectedDocumentType,
              let frontData = frontImageData,
              let selfieData = selfieImageData else {
            throw APIError.validationError("Please capture all required documents")
        }
        
        isLoading = true
        error = nil
        uploadProgress = 0
        defer {
            isLoading = false
            uploadProgress = 0
        }
        
        // Upload front
        uploadProgress = 0.1
        frontDocumentId = try await uploadDocument(
            imageData: frontData,
            type: documentType.rawValue,
            side: "front"
        )
        uploadProgress = 0.35
        
        // Upload back if required
        if documentType.requiresBackSide, let backData = backImageData {
            backDocumentId = try await uploadDocument(
                imageData: backData,
                type: documentType.rawValue,
                side: "back"
            )
        }
        uploadProgress = 0.6
        
        // Upload selfie
        selfieDocumentId = try await uploadDocument(
            imageData: selfieData,
            type: "selfie",
            side: "front"
        )
        uploadProgress = 0.85
        
        // Submit for verification
        try await submitVerification()
        uploadProgress = 1.0
    }
    
    // MARK: - Submit Verification
    private func submitVerification() async throws {
        guard let documentType = selectedDocumentType,
              let frontId = frontDocumentId,
              let selfieId = selfieDocumentId else {
            throw APIError.validationError("Missing required documents")
        }
        
        let request = KYCSubmitRequest(
            documentFrontId: frontId,
            documentBackId: backDocumentId,
            selfieId: selfieId,
            documentType: documentType.rawValue
        )
        
        let _: APIResponse<KYCStatusResponse> = try await client.request(
            endpoint: KYCAPI.submitVerification,
            method: .post,
            body: request
        )
        
        kycStatus = .pending
    }
    
    // MARK: - Reset
    func reset() {
        selectedDocumentType = nil
        frontImageData = nil
        backImageData = nil
        selfieImageData = nil
        frontDocumentId = nil
        backDocumentId = nil
        selfieDocumentId = nil
        error = nil
        uploadProgress = 0
    }
    
    // MARK: - Document Scanner Availability
    #if os(iOS)
    var isDocumentScannerAvailable: Bool {
        if #available(iOS 16.0, *) {
            return VNDocumentCameraViewController.isSupported
        }
        return false
    }
    #else
    var isDocumentScannerAvailable: Bool { false }
    #endif
}
