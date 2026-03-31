//
//  SocialSignInButtons.swift
//  GozPay
//
//  Reusable social sign-in buttons: Sign in with Apple + Continue with Google.
//

import AuthenticationServices
import SwiftUI

// MARK: - Apple Sign In Button

struct AppleSignInButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 18, weight: .semibold))
                Text("Sign in with Apple")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Capsule().fill(Color.black))
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Google Sign In Button

struct GoogleSignInButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                // Canvas-drawn Google "G" logo (no image asset needed)
                GoogleGLogo()
                    .frame(width: 20, height: 20)
                
                Text("Continue with Google")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(GozColors.dark)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                Capsule()
                    .fill(Color.white)
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.black.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Canvas-drawn Google "G"

private struct GoogleGLogo: View {
    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w / 2
            let cy = h / 2
            let r = min(w, h) / 2 * 0.85
            let thickness = r * 0.38
            
            // Blue arc (top-right → bottom-right, 315° to 45°)
            drawArc(in: &context, center: CGPoint(x: cx, y: cy), radius: r,
                    thickness: thickness,
                    startAngle: .degrees(-45), endAngle: .degrees(45),
                    color: Color(hex: "4285F4"))
            
            // Green arc (bottom-right → bottom-left, 45° to 135°)
            drawArc(in: &context, center: CGPoint(x: cx, y: cy), radius: r,
                    thickness: thickness,
                    startAngle: .degrees(45), endAngle: .degrees(135),
                    color: Color(hex: "34A853"))
            
            // Yellow arc (bottom-left → top-left, 135° to 215°)
            drawArc(in: &context, center: CGPoint(x: cx, y: cy), radius: r,
                    thickness: thickness,
                    startAngle: .degrees(135), endAngle: .degrees(215),
                    color: Color(hex: "FBBC05"))
            
            // Red arc (top-left → top-right, 215° to 315°)
            drawArc(in: &context, center: CGPoint(x: cx, y: cy), radius: r,
                    thickness: thickness,
                    startAngle: .degrees(215), endAngle: .degrees(315),
                    color: Color(hex: "EA4335"))
            
            // Horizontal bar extending right from center (the "G" crossbar)
            let barHeight = thickness * 0.7
            let barRect = CGRect(
                x: cx - r * 0.05,
                y: cy - barHeight / 2,
                width: r + thickness * 0.3,
                height: barHeight
            )
            context.fill(Path(barRect), with: .color(Color(hex: "4285F4")))
        }
    }
    
    private func drawArc(in context: inout GraphicsContext, center: CGPoint, radius: CGFloat,
                         thickness: CGFloat, startAngle: Angle, endAngle: Angle, color: Color) {
        var path = Path()
        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: thickness, lineCap: .butt))
    }
}

// MARK: - Combined Social Buttons Stack

struct SocialSignInButtonsStack: View {
    let onAppleSignIn: () -> Void
    let onGoogleSignIn: () -> Void
    var isLoading: Bool = false
    
    var body: some View {
        VStack(spacing: 12) {
            AppleSignInButton(action: onAppleSignIn)
                .disabled(isLoading)
                .opacity(isLoading ? 0.5 : 1)
            
            GoogleSignInButton(action: onGoogleSignIn)
                .disabled(isLoading)
                .opacity(isLoading ? 0.5 : 1)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        SocialSignInButtonsStack(
            onAppleSignIn: {},
            onGoogleSignIn: {}
        )
    }
    .padding(24)
    .background(Color(hex: "F5F3FF"))
}
