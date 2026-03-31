//
//  KYCVerificationView.swift
//  GozPay
//
//  KYC identity verification with document scanning
//

import SwiftUI
#if canImport(PhotosUI)
import PhotosUI
#endif

struct KYCVerificationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var kycService = KYCService.shared
    @State private var currentStep: KYCStep = .selectDocument
    @State private var showImagePicker = false
    @State private var imagePickerTarget: ImagePickerTarget = .front
    @State private var showCamera = false
    @State private var showError = false
    @State private var isSubmitting = false
    @State private var isComplete = false
    
    #if canImport(PhotosUI)
    @State private var selectedPhoto: PhotosPickerItem?
    #endif
    
    enum ImagePickerTarget {
        case front, back, selfie
    }
    
    private var totalSteps: Int {
        guard let docType = kycService.selectedDocumentType else { return 4 }
        return docType.requiresBackSide ? 5 : 4
    }
    
    var body: some View {
        NavigationStack {
            if isComplete {
                verificationSubmittedView
            } else {
                VStack(spacing: 0) {
                    // Progress bar
                    progressBar
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            switch currentStep {
                            case .selectDocument:
                                documentTypeSelection
                            case .scanFront:
                                documentCaptureStep(
                                    title: "Scan Front Side",
                                    subtitle: "Take a clear photo of the front of your \(kycService.selectedDocumentType?.displayName ?? "document")",
                                    imageData: kycService.frontImageData,
                                    target: .front
                                )
                            case .scanBack:
                                documentCaptureStep(
                                    title: "Scan Back Side",
                                    subtitle: "Take a clear photo of the back of your \(kycService.selectedDocumentType?.displayName ?? "document")",
                                    imageData: kycService.backImageData,
                                    target: .back
                                )
                            case .selfie:
                                selfieCaptureStep
                            case .review:
                                reviewStep
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        .padding(.bottom, 120)
                    }
                    
                    // Bottom action
                    bottomAction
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
                            .offset(x: -60, y: -300)
                        
                        Circle()
                            .fill(GozColors.electricBlue.opacity(0.06))
                            .frame(width: 200, height: 200)
                            .blur(radius: 70)
                            .offset(x: 100, y: -150)
                    }
                )
                .navigationTitle("Identity Verification")
                .inlineNavigationBar()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(GozColors.dark)
                        }
                    }
                }
                .alert("Error", isPresented: $showError) {
                    Button("OK", role: .cancel) { }
                } message: {
                    Text(kycService.error ?? "An error occurred")
                }
            }
        }
    }
    
    // MARK: - Progress Bar
    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                ForEach(0..<totalSteps, id: \.self) { step in
                    Capsule()
                        .fill(step <= currentStep.rawValue ? GozColors.primaryPurple : GozColors.border)
                        .frame(height: 4)
                        .animation(.spring(response: 0.4), value: currentStep)
                }
            }
            .padding(.horizontal, 24)
            
            Text("\(currentStep.title)")
                .font(GozTypography.caption())
                .foregroundColor(GozColors.gray)
        }
        .padding(.top, 16)
    }
    
    // MARK: - Document Type Selection
    private var documentTypeSelection: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Select Document Type")
                    .font(GozTypography.heading2())
                    .foregroundColor(GozColors.dark)
                Text("Choose a valid government-issued ID for verification")
                    .font(GozTypography.bodySmall())
                    .foregroundColor(GozColors.gray)
            }
            
            ForEach(KYCDocumentType.allCases) { docType in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        kycService.selectedDocumentType = docType
                    }
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                                .fill(kycService.selectedDocumentType == docType
                                      ? GozColors.primaryLight : GozColors.backgroundLight)
                                .frame(width: 52, height: 52)
                            Image(systemName: docType.icon)
                                .font(.system(size: 22))
                                .foregroundColor(kycService.selectedDocumentType == docType
                                                 ? GozColors.primaryPurple : GozColors.gray)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(docType.displayName)
                                .font(GozTypography.labelMedium())
                                .foregroundColor(GozColors.dark)
                            Text(docType.requiresBackSide ? "Front & back required" : "Front side only")
                                .font(GozTypography.caption())
                                .foregroundColor(GozColors.gray)
                        }
                        
                        Spacer()
                        
                        if kycService.selectedDocumentType == docType {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GozColors.primaryPurple)
                                .font(.system(size: 22))
                        } else {
                            Circle()
                                .stroke(GozColors.border, lineWidth: 1.5)
                                .frame(width: 22, height: 22)
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                            .fill(GozColors.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                                    .stroke(kycService.selectedDocumentType == docType
                                            ? GozColors.primaryPurple.opacity(0.3) : Color.clear, lineWidth: 1.5)
                            )
                    )
                    .gozCardShadow()
                }
            }
            
            // OFAC/AML notice
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "shield.checkered")
                    .foregroundColor(GozColors.info)
                    .font(.system(size: 14))
                Text("Your identity is verified securely in compliance with FinCEN, OFAC, and AML/KYC regulations. Your documents are encrypted end-to-end.")
                    .font(GozTypography.caption())
                    .foregroundColor(GozColors.gray)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusSmall)
                    .fill(GozColors.infoLight)
            )
        }
    }
    
    // MARK: - Document Capture Step
    private func documentCaptureStep(title: String, subtitle: String, imageData: Data?, target: ImagePickerTarget) -> some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(GozTypography.heading2())
                    .foregroundColor(GozColors.dark)
                Text(subtitle)
                    .font(GozTypography.bodySmall())
                    .foregroundColor(GozColors.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Document preview / capture area
            ZStack {
                RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                    .fill(.clear)
                    .frame(height: 240)
                    .gozGlass(cornerRadius: GozShapes.radiusXL)
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                            .foregroundColor(imageData != nil ? GozColors.success : GozColors.border)
                    )
                
                if let imageData, let image = imageFromData(imageData) {
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusLarge))
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "camera.viewfinder")
                            .font(.system(size: 48))
                            .foregroundColor(GozColors.grayLight)
                        Text("Tap to capture")
                            .font(GozTypography.labelMedium())
                            .foregroundColor(GozColors.gray)
                    }
                }
            }
            .onTapGesture {
                imagePickerTarget = target
                showImagePicker = true
            }
            
            // Capture buttons
            HStack(spacing: 16) {
                #if canImport(PhotosUI)
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    HStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle")
                        Text("Gallery")
                    }
                    .font(GozTypography.labelMedium())
                    .foregroundColor(GozColors.primaryPurple)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .fill(GozColors.primaryLight)
                    )
                }
                .onChange(of: selectedPhoto) { _, newValue in
                    if let newValue {
                        loadPhoto(newValue, target: target)
                    }
                }
                #endif
                
                Button {
                    imagePickerTarget = target
                    showCamera = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "camera.fill")
                        Text("Camera")
                    }
                    .font(GozTypography.labelMedium())
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .fill(GozColors.primaryGradient)
                    )
                }
            }
            
            // Tips
            VStack(alignment: .leading, spacing: 8) {
                Text("Tips for a good photo:")
                    .font(GozTypography.labelSmall())
                    .foregroundColor(GozColors.dark)
                TipRow(text: "Place document on a flat, dark surface")
                TipRow(text: "Ensure all four corners are visible")
                TipRow(text: "Avoid glare and shadows")
                TipRow(text: "Make sure text is clearly readable")
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(GozColors.white)
            )
            .gozCardShadow()
        }
    }
    
    // MARK: - Selfie Step
    private var selfieCaptureStep: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Take a Selfie")
                    .font(GozTypography.heading2())
                    .foregroundColor(GozColors.dark)
                Text("We need to verify your face matches your document")
                    .font(GozTypography.bodySmall())
                    .foregroundColor(GozColors.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Selfie preview
            ZStack {
                Circle()
                    .fill(GozColors.white)
                    .frame(width: 220, height: 220)
                    .overlay(
                        Circle()
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8]))
                            .foregroundColor(kycService.selfieImageData != nil ? GozColors.success : GozColors.border)
                    )
                
                if let imageData = kycService.selfieImageData, let image = imageFromData(imageData) {
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 210, height: 210)
                        .clipShape(Circle())
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "person.crop.circle")
                            .font(.system(size: 56))
                            .foregroundColor(GozColors.grayLight)
                        Text("Tap to take selfie")
                            .font(GozTypography.labelMedium())
                            .foregroundColor(GozColors.gray)
                    }
                }
            }
            .onTapGesture {
                imagePickerTarget = .selfie
                showCamera = true
            }
            
            // Selfie button
            Button {
                imagePickerTarget = .selfie
                showCamera = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                    Text("Take Selfie")
                }
                .font(GozTypography.labelMedium())
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(GozColors.primaryGradient)
                )
            }
            
            // Selfie tips
            VStack(alignment: .leading, spacing: 8) {
                TipRow(text: "Face the camera directly")
                TipRow(text: "Ensure good lighting on your face")
                TipRow(text: "Remove sunglasses or hats")
                TipRow(text: "Keep a neutral expression")
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(GozColors.white)
            )
            .gozCardShadow()
        }
    }
    
    // MARK: - Review Step
    private var reviewStep: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Review Your Documents")
                    .font(GozTypography.heading2())
                    .foregroundColor(GozColors.dark)
                Text("Make sure all images are clear and readable")
                    .font(GozTypography.bodySmall())
                    .foregroundColor(GozColors.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Document type
            HStack(spacing: 12) {
                Image(systemName: kycService.selectedDocumentType?.icon ?? "doc")
                    .foregroundColor(GozColors.primaryPurple)
                Text(kycService.selectedDocumentType?.displayName ?? "")
                    .font(GozTypography.labelMedium())
                    .foregroundColor(GozColors.dark)
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(GozColors.success)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(GozColors.successLight)
            )
            
            // Front image preview
            documentPreview(title: "Front Side", imageData: kycService.frontImageData)
            
            // Back image preview
            if kycService.selectedDocumentType?.requiresBackSide == true {
                documentPreview(title: "Back Side", imageData: kycService.backImageData)
            }
            
            // Selfie preview
            documentPreview(title: "Selfie", imageData: kycService.selfieImageData)
            
            // Upload progress
            if isSubmitting {
                VStack(spacing: 8) {
                    ProgressView(value: kycService.uploadProgress)
                        .tint(GozColors.primaryPurple)
                    Text("Uploading documents... \(Int(kycService.uploadProgress * 100))%")
                        .font(GozTypography.caption())
                        .foregroundColor(GozColors.gray)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(GozColors.white)
                )
            }
        }
    }
    
    private func documentPreview(title: String, imageData: Data?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(GozTypography.labelSmall())
                .foregroundColor(GozColors.gray)
            
            if let imageData, let image = imageFromData(imageData) {
                image
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 120)
                    .clipShape(RoundedRectangle(cornerRadius: GozShapes.radiusMedium))
                    .frame(maxWidth: .infinity)
            } else {
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(GozColors.border.opacity(0.3))
                    .frame(height: 80)
                    .overlay(
                        Text("Not captured")
                            .font(GozTypography.caption())
                            .foregroundColor(GozColors.gray)
                    )
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                .fill(GozColors.white)
        )
        .gozCardShadow()
    }
    
    // MARK: - Bottom Action
    private var bottomAction: some View {
        VStack(spacing: 12) {
            if currentStep == .review {
                GozPrimaryButton(
                    title: "Submit Verification",
                    icon: "checkmark.seal.fill",
                    isLoading: isSubmitting,
                    isDisabled: !canSubmit
                ) {
                    submitVerification()
                }
            } else {
                GozPrimaryButton(
                    title: "Continue",
                    icon: "arrow.right",
                    isDisabled: !isCurrentStepValid
                ) {
                    advanceStep()
                }
            }
            
            if currentStep != .selectDocument {
                GozTextButton(title: "Back") {
                    goBack()
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    // MARK: - Success View
    private var verificationSubmittedView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(GozColors.successLight)
                    .frame(width: 140, height: 140)
                Circle()
                    .fill(GozColors.success)
                    .frame(width: 100, height: 100)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 8) {
                Text("Verification Submitted!")
                    .font(GozTypography.displayMedium())
                    .foregroundColor(GozColors.dark)
                Text("We're reviewing your documents. This typically takes 1-2 business days. We'll notify you once verified.")
                    .font(GozTypography.bodyMedium())
                    .foregroundColor(GozColors.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            // Status indicator
            HStack(spacing: 8) {
                Image(systemName: "clock.fill")
                    .foregroundColor(GozColors.warning)
                Text("Status: Pending Review")
                    .font(GozTypography.labelMedium())
                    .foregroundColor(GozColors.warning)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(GozColors.warningLight)
            )
            
            Spacer()
            
            GozPrimaryButton(title: "Done") {
                dismiss()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(
            LinearGradient(
                colors: [Color(hex: "F8F7FF"), Color(hex: "EDE9FE"), Color(hex: "F5F3FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
    
    // MARK: - Navigation Logic
    private var isCurrentStepValid: Bool {
        switch currentStep {
        case .selectDocument: return kycService.selectedDocumentType != nil
        case .scanFront: return kycService.frontImageData != nil
        case .scanBack: return kycService.backImageData != nil
        case .selfie: return kycService.selfieImageData != nil
        case .review: return true
        }
    }
    
    private var canSubmit: Bool {
        kycService.frontImageData != nil &&
        kycService.selfieImageData != nil &&
        (!kycService.selectedDocumentType!.requiresBackSide || kycService.backImageData != nil)
    }
    
    private func advanceStep() {
        withAnimation(.spring(response: 0.4)) {
            switch currentStep {
            case .selectDocument: currentStep = .scanFront
            case .scanFront:
                if kycService.selectedDocumentType?.requiresBackSide == true {
                    currentStep = .scanBack
                } else {
                    currentStep = .selfie
                }
            case .scanBack: currentStep = .selfie
            case .selfie: currentStep = .review
            case .review: break
            }
        }
    }
    
    private func goBack() {
        withAnimation(.spring(response: 0.4)) {
            switch currentStep {
            case .selectDocument: break
            case .scanFront: currentStep = .selectDocument
            case .scanBack: currentStep = .scanFront
            case .selfie:
                if kycService.selectedDocumentType?.requiresBackSide == true {
                    currentStep = .scanBack
                } else {
                    currentStep = .scanFront
                }
            case .review: currentStep = .selfie
            }
        }
    }
    
    private func submitVerification() {
        isSubmitting = true
        Task {
            do {
                try await kycService.uploadAllDocuments()
                await MainActor.run {
                    isSubmitting = false
                    withAnimation {
                        isComplete = true
                    }
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    showError = true
                }
            }
        }
    }
    
    // MARK: - Image Helpers
    private func imageFromData(_ data: Data) -> Image? {
        #if os(iOS) || os(visionOS)
        guard let uiImage = UIImage(data: data) else { return nil }
        return Image(uiImage: uiImage)
        #elseif os(macOS)
        guard let nsImage = NSImage(data: data) else { return nil }
        return Image(nsImage: nsImage)
        #endif
    }
    
    #if canImport(PhotosUI)
    private func loadPhoto(_ item: PhotosPickerItem, target: ImagePickerTarget) {
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self) else { return }
            await MainActor.run {
                switch target {
                case .front: kycService.frontImageData = data
                case .back: kycService.backImageData = data
                case .selfie: kycService.selfieImageData = data
                }
            }
        }
    }
    #endif
}

// MARK: - Tip Row
struct TipRow: View {
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12))
                .foregroundColor(GozColors.success)
            Text(text)
                .font(GozTypography.caption())
                .foregroundColor(GozColors.gray)
        }
    }
}

#Preview {
    KYCVerificationView()
}
