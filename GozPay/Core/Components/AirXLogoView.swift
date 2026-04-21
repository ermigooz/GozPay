//
//  AirXLogoView.swift
//  GozPay
//
//  AirX logo using the brand PNG asset with swoosh trail animation.
//

import SwiftUI

// MARK: - Swoosh Trail Shape

/// Traces the swoosh path from the logo: starts at the arrowhead (upper-left),
/// sweeps down under the text, and exits to the right past the X.
private struct SwooshTrailShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let start = CGPoint(x: rect.width * 0.08, y: rect.height * 0.18)
        let cp1a = CGPoint(x: rect.width * -0.02, y: rect.height * 0.55)
        let cp1b = CGPoint(x: rect.width * 0.08, y: rect.height * 0.92)
        let mid = CGPoint(x: rect.width * 0.42, y: rect.height * 0.88)
        let cp2a = CGPoint(x: rect.width * 0.68, y: rect.height * 0.85)
        let cp2b = CGPoint(x: rect.width * 0.85, y: rect.height * 0.55)
        let end = CGPoint(x: rect.width * 0.97, y: rect.height * 0.38)

        p.move(to: start)
        p.addCurve(to: mid, control1: cp1a, control2: cp1b)
        p.addCurve(to: end, control1: cp2a, control2: cp2b)
        return p
    }
}

/// Animatable wrapper that keeps trim(from:to:) in valid 0...1 range
/// while creating a sliding-window effect along the path.
private struct SwooshTrailView: View {
    let width: CGFloat
    let height: CGFloat
    let strokeWidth: CGFloat
    var progress: CGFloat
    var opacity: Double

    private let windowLength: CGFloat = 0.3

    private var trimFrom: CGFloat {
        max(0, min(progress - windowLength, 1))
    }

    private var trimTo: CGFloat {
        max(0, min(progress, 1))
    }

    var body: some View {
        SwooshTrailShape()
            .trim(from: trimFrom, to: trimTo)
            .stroke(
                LinearGradient(
                    colors: [
                        GozColors.airXSwooshEnd.opacity(0),
                        Color.white.opacity(0.85),
                        GozColors.airXSwooshMid.opacity(0.6)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
            )
            .blur(radius: max(3, strokeWidth * 0.6))
            .opacity(opacity)
            .frame(width: width, height: height)
    }
}

// MARK: - Full Logo View (Splash, Sign-In)

struct AirXLogoView: View {
    let width: CGFloat
    var isAnimated: Bool = true
    var caption: String? = nil
    var showsGlassPlate: Bool = true
    var compact: Bool = false

    @State private var appeared = false
    @State private var logoScale: CGFloat = 0.88
    @State private var logoOpacity = 0.0
    @State private var glowPulse = 0.5
    @State private var trailProgress: CGFloat = 0
    @State private var trailOpacity = 0.0
    @State private var sheenOffset: CGFloat = -0.4

    // Logo aspect ratio from the cropped PNG (~1910x790 ≈ 2.42:1)
    private var logoImageWidth: CGFloat { compact ? width * 0.88 : width * 0.92 }
    private var logoImageHeight: CGFloat { logoImageWidth / 2.42 }

    var body: some View {
        VStack(spacing: compact ? 4 : 12) {
            ZStack {
                ambientGlow

                SwooshTrailView(
                    width: logoImageWidth,
                    height: logoImageHeight,
                    strokeWidth: compact ? width * 0.02 : width * 0.025,
                    progress: trailProgress,
                    opacity: trailOpacity
                )

                Image("airx_logo")
                    .resizable()
                    .renderingMode(.original)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: logoImageWidth)
                    .overlay { sheenOverlay }
                    .scaleEffect(logoScale)
                    .opacity(logoOpacity)
            }
            .frame(width: width, height: logoImageHeight + 24)

            if let caption, !caption.isEmpty {
                Text(caption)
                    .font(.system(size: compact ? 9 : 11, weight: .bold, design: .rounded))
                    .tracking(compact ? 1.5 : 2.6)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                GozColors.airXWordmarkTop.opacity(0.7),
                                GozColors.airXSwooshEnd.opacity(0.7)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .opacity(appeared ? 1 : 0)
            }
        }
        .onAppear(perform: startAnimations)
    }

    // MARK: - Ambient Glow

    private var ambientGlow: some View {
        ZStack {
            Ellipse()
                .fill(GozColors.airXWordmarkTop.opacity(glowPulse * 0.22))
                .frame(width: width * 0.4, height: logoImageHeight * 0.7)
                .blur(radius: compact ? 20 : 30)
                .offset(x: -width * 0.1)

            Ellipse()
                .fill(GozColors.airXSwooshEnd.opacity(glowPulse * 0.18))
                .frame(width: width * 0.5, height: logoImageHeight * 0.6)
                .blur(radius: compact ? 18 : 26)
                .offset(x: width * 0.15, y: 6)
        }
    }

    // MARK: - Sheen Overlay

    private var sheenOverlay: some View {
        LinearGradient(
            stops: [
                .init(color: .white.opacity(0), location: max(0, sheenOffset - 0.1)),
                .init(color: .white.opacity(0.3), location: max(0.01, min(0.99, sheenOffset))),
                .init(color: .white.opacity(0), location: min(1, sheenOffset + 0.1))
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .blendMode(.screen)
        .allowsHitTesting(false)
    }

    // MARK: - Animations

    private func startAnimations() {
        guard isAnimated else {
            appeared = true
            logoScale = 1
            logoOpacity = 1
            sheenOffset = 1.0
            trailProgress = 1.0
            return
        }

        // 1. Logo fades and scales in
        withAnimation(.spring(response: 0.8, dampingFraction: 0.75)) {
            logoScale = 1
            logoOpacity = 1
        }

        // 2. Caption fades in
        withAnimation(.easeIn(duration: 0.35).delay(0.4)) {
            appeared = true
        }

        // 3. Swoosh trail follows the arrow path (0 → 1.0, window slides along)
        withAnimation(.easeIn(duration: 0.15).delay(0.5)) {
            trailOpacity = 1
        }
        withAnimation(.easeInOut(duration: compact ? 0.9 : 1.2).delay(0.5)) {
            trailProgress = 1.0
        }
        withAnimation(.easeOut(duration: 0.4).delay(compact ? 1.3 : 1.6)) {
            trailOpacity = 0
        }

        // 4. Sheen sweeps across
        withAnimation(.easeInOut(duration: 0.8).delay(1.0)) {
            sheenOffset = 1.0
        }

        // 5. Gentle glow pulse loop
        withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
            glowPulse = 0.8
        }
    }
}

// MARK: - Inline Logo (Receipts, Headers)

struct AirXInlineLogo: View {
    var size: CGFloat = 22

    var body: some View {
        Image("airx_logo")
            .resizable()
            .renderingMode(.original)
            .aspectRatio(contentMode: .fit)
            .frame(height: size)
    }
}

// MARK: - Previews

#Preview("Full Logo") {
    ZStack {
        LinearGradient(
            colors: [Color(hex: "FCFBFF"), Color(hex: "F1EDFF"), Color(hex: "FFF6FB")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()

        AirXLogoView(width: 280, caption: "GLOBAL TRANSFERS, REFINED", showsGlassPlate: false)
    }
}

#Preview("Compact - Sign In") {
    ZStack {
        Color(hex: "FCFBFF").ignoresSafeArea()
        AirXLogoView(width: 200, showsGlassPlate: false, compact: true)
    }
}

#Preview("Inline") {
    AirXInlineLogo(size: 28)
        .padding()
}
