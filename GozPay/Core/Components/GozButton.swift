//
//  GozButton.swift
//  GozPay
//
//  Premium button components with micro-interactions
//

import SwiftUI

// MARK: - Primary Button
struct GozPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button {
            action()
        } label: {
            ZStack {
                // Multi-layer gradient background
                RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                    .fill(
                        isDisabled
                        ? LinearGradient(colors: [GozColors.grayLight, GozColors.gray.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : GozColors.primaryGradient
                    )
                
                // Glossy shine overlay
                if !isDisabled {
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.25), Color.white.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                }
                
                // Content
                HStack(spacing: 10) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        if let icon {
                            Image(systemName: icon)
                                .font(.system(size: 16, weight: .semibold))
                        }
                        Text(title)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .tracking(0.3)
                    }
                }
                .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .gozElevatedShadow()
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
        }
        .disabled(isDisabled || isLoading)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - Secondary Button
struct GozSecondaryButton: View {
    let title: String
    var icon: String? = nil
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .semibold))
                }
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .tracking(0.2)
            }
            .foregroundColor(GozColors.primaryPurple)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .fill(GozColors.primaryLight.opacity(0.4))
                    RoundedRectangle(cornerRadius: GozShapes.radiusMedium)
                        .stroke(
                            LinearGradient(
                                colors: [GozColors.primaryPurple.opacity(0.4), GozColors.accentPurple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// MARK: - Text Button
struct GozTextButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(GozColors.primaryPurple)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(
                    Capsule()
                        .fill(GozColors.primaryPurple.opacity(0.08))
                )
        }
    }
}

// MARK: - Icon Button
struct GozIconButton: View {
    let icon: String
    var size: CGFloat = 48
    var backgroundColor: Color = GozColors.primaryLight
    var iconColor: Color = GozColors.primaryPurple
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(iconColor)
                .frame(width: size, height: size)
                .background(
                    ZStack {
                        Circle().fill(backgroundColor)
                        Circle().fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.5), Color.white.opacity(0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }
                )
                .gozCardShadow()
                .scaleEffect(isPressed ? 0.9 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isPressed)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
