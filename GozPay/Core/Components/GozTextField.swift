//
//  GozTextField.swift
//  GozPay
//
//  Premium text field with floating label and micro-animations
//

import SwiftUI

struct GozTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String? = nil
    var isSecure: Bool = false
    var errorMessage: String? = nil
    
    @State private var isSecureVisible = false
    @FocusState private var isFocused: Bool
    
    private var showFloatingLabel: Bool {
        isFocused || !text.isEmpty
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(isFocused ? GozColors.white : GozColors.offWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                            .stroke(
                                errorMessage != nil ? GozColors.danger :
                                    isFocused ? GozColors.primaryPurple : GozColors.border.opacity(0.5),
                                lineWidth: isFocused ? 1.8 : 0.8
                            )
                    )
                    .shadow(
                        color: isFocused ? GozColors.primaryPurple.opacity(0.1) : Color.clear,
                        radius: isFocused ? 8 : 0,
                        y: isFocused ? 4 : 0
                    )
                
                HStack(spacing: 12) {
                    // Animated icon
                    if let icon {
                        ZStack {
                            Circle()
                                .fill(isFocused ? GozColors.primaryPurple.opacity(0.1) : Color.clear)
                                .frame(width: 32, height: 32)
                            
                            Image(systemName: icon)
                                .font(.system(size: 15, weight: isFocused ? .semibold : .regular))
                                .foregroundColor(
                                    errorMessage != nil ? GozColors.danger :
                                        isFocused ? GozColors.primaryPurple : GozColors.grayLight
                                )
                        }
                        .animation(.easeInOut(duration: 0.2), value: isFocused)
                    }
                    
                    // Field + floating label
                    VStack(alignment: .leading, spacing: 0) {
                        if showFloatingLabel {
                            Text(placeholder)
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                                .foregroundColor(
                                    errorMessage != nil ? GozColors.danger :
                                        isFocused ? GozColors.primaryPurple : GozColors.grayLight
                                )
                                .transition(.asymmetric(
                                    insertion: .move(edge: .bottom).combined(with: .opacity),
                                    removal: .opacity
                                ))
                        }
                        
                        if isSecure && !isSecureVisible {
                            SecureField(showFloatingLabel ? "" : placeholder, text: $text)
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .focused($isFocused)
                        } else {
                            TextField(showFloatingLabel ? "" : placeholder, text: $text)
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                #if !os(macOS)
                                .textInputAutocapitalization(.never)
                                #endif
                                .focused($isFocused)
                        }
                    }
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showFloatingLabel)
                    
                    // Secure toggle
                    if isSecure {
                        Button {
                            isSecureVisible.toggle()
                        } label: {
                            Image(systemName: isSecureVisible ? "eye.slash.fill" : "eye.fill")
                                .font(.system(size: 14))
                                .foregroundColor(GozColors.grayLight)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .frame(height: 58)
            .animation(.easeInOut(duration: 0.2), value: isFocused)
            
            if let error = errorMessage {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 11))
                    Text(error)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                }
                .foregroundColor(GozColors.danger)
                .padding(.leading, 4)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}
