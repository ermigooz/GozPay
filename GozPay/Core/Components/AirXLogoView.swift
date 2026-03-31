//
//  AirXLogoView.swift
//  GozPay
//
//  AirX logo using the official brand image with glossy effects,
//  swoosh trail animation, and premium treatments.
//

import SwiftUI

// MARK: - Swoosh Trail Path

/// A swoosh curve that mirrors the logo's arc — starts bottom-left,
/// sweeps under the text and curls up to the right with an arrow tip.
private struct SwooshPath: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height

        // Start from left side, mid-height
        p.move(to: CGPoint(x: w * 0.08, y: h * 0.32))

        // Sweep down and right (the main underline arc)
        p.addCurve(
            to: CGPoint(x: w * 0.55, y: h * 0.78),
            control1: CGPoint(x: w * 0.15, y: h * 0.65),
            control2: CGPoint(x: w * 0.35, y: h * 0.82)
        )

        // Continue sweeping right and curling up
        p.addCurve(
            to: CGPoint(x: w * 0.92, y: h * 0.28),
            control1: CGPoint(x: w * 0.75, y: h * 0.74),
            control2: CGPoint(x: w * 0.88, y: h * 0.48)
        )

        return p
    }
}

// MARK: - Full Animated Logo

struct AirXLogoView: View {
    let width: CGFloat
    var isAnimated: Bool = true
    var caption: String? = nil
    var showsGlassPlate: Bool = true
    var compact: Bool = false

    // Animation states
    @State private var appeared = false
    @State private var sheenOffset: CGFloat = -1.2
    @State private var glowPulse: CGFloat = 0.4
    @State private var logoScale: CGFloat = 0.88
    @State private var logoOpacity: Double = 0

    // Swoosh trail animation
    @State private var swooshProgress: CGFloat = 0
    @State private var swooshOpacity: Double = 0
    @State private var swooshGlowOpacity: Double = 0

    private let purpleColor = Color(red: 0.47, green: 0.19, blue: 0.68)
    private let pinkColor   = Color(red: 1.0,  green: 0.25, blue: 0.76)

    /// Logo aspect ratio from the source image (3142 x 1344)
    private let aspectRatio: CGFloat = 3142.0 / 1344.0
    private var logoHeight: CGFloat { width / aspectRatio }

    var body: some View {
        VStack(spacing: compact ? 6 : 14) {
            ZStack {
                // Ambient glow behind logo
                if showsGlassPlate {
                    ambientGlow
                }

                // Swoosh trail drawn behind logo
                swooshTrail

                // The logo image with glossy treatment
                glossyLogo
            }
            .frame(width: width, height: logoHeight + (showsGlassPlate ? 20 : 0))

            // Caption
            if let caption, !caption.isEmpty {
                Text(caption)
                    .font(.system(size: compact ? 9 : 12, weight: .bold, design: .rounded))
                    .tracking(compact ? 1.5 : 2.5)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [purpleColor.opacity(0.65), pinkColor.opacity(0.65)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .multilineTextAlignment(.center)
                    .opacity(appeared ? 1 : 0)
            }
        }
        .onAppear { startAnimations() }
    }

    // MARK: - Ambient Glow

    private var ambientGlow: some View {
        ZStack {
            Ellipse()
                .fill(purpleColor.opacity(glowPulse * 0.35))
                .frame(width: width * 0.55, height: logoHeight * 0.7)
                .blur(radius: 30)
                .offset(x: -width * 0.12, y: 4)

            Ellipse()
                .fill(pinkColor.opacity(glowPulse * 0.3))
                .frame(width: width * 0.45, height: logoHeight * 0.6)
                .blur(radius: 25)
                .offset(x: width * 0.15, y: 4)
        }
    }

    // MARK: - Swoosh Trail

    private var swooshTrail: some View {
        ZStack {
            // Soft glow trail (wider, blurred)
            SwooshPath()
                .trim(from: 0, to: swooshProgress)
                .stroke(
                    LinearGradient(
                        colors: [
                            pinkColor.opacity(0.6),
                            purpleColor.opacity(0.4),
                            pinkColor.opacity(0.3)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: compact ? 4 : 6, lineCap: .round)
                )
                .blur(radius: compact ? 6 : 10)
                .opacity(swooshGlowOpacity)

            // Sharp trail line (comet tail)
            SwooshPath()
                .trim(from: max(0, swooshProgress - 0.35), to: swooshProgress)
                .stroke(
                    LinearGradient(
                        colors: [
                            pinkColor.opacity(0.0),
                            pinkColor.opacity(0.7),
                            .white.opacity(0.9)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: compact ? 2 : 3, lineCap: .round)
                )
                .opacity(swooshOpacity)

            // Leading particle dot — position computed from the swoosh curve
            Circle()
                .fill(.white)
                .frame(width: compact ? 4 : 6, height: compact ? 4 : 6)
                .shadow(color: pinkColor, radius: 8)
                .shadow(color: .white.opacity(0.8), radius: 3)
                .position(swooshPoint(at: swooshProgress, in: CGSize(width: width, height: logoHeight)))
                .opacity(swooshOpacity)
        }
        .frame(width: width, height: logoHeight)
        .allowsHitTesting(false)
    }

    /// Compute a point along the swoosh curve at a given `t` (0…1)
    /// by evaluating the two cubic Béziers that form the path.
    private func swooshPoint(at t: CGFloat, in size: CGSize) -> CGPoint {
        let w = size.width
        let h = size.height
        let clamped = max(0, min(1, t))

        // First Bézier: t in 0…0.5 → curve segment 1
        // Second Bézier: t in 0.5…1 → curve segment 2
        if clamped <= 0.5 {
            let localT = clamped / 0.5
            return cubicBezier(
                localT,
                p0: CGPoint(x: w * 0.08, y: h * 0.32),
                p1: CGPoint(x: w * 0.15, y: h * 0.65),
                p2: CGPoint(x: w * 0.35, y: h * 0.82),
                p3: CGPoint(x: w * 0.55, y: h * 0.78)
            )
        } else {
            let localT = (clamped - 0.5) / 0.5
            return cubicBezier(
                localT,
                p0: CGPoint(x: w * 0.55, y: h * 0.78),
                p1: CGPoint(x: w * 0.75, y: h * 0.74),
                p2: CGPoint(x: w * 0.88, y: h * 0.48),
                p3: CGPoint(x: w * 0.92, y: h * 0.28)
            )
        }
    }

    /// Standard cubic Bézier evaluation.
    private func cubicBezier(_ t: CGFloat, p0: CGPoint, p1: CGPoint, p2: CGPoint, p3: CGPoint) -> CGPoint {
        let mt = 1 - t
        let mt2 = mt * mt
        let t2 = t * t
        let a = mt2 * mt
        let b = 3 * mt2 * t
        let c = 3 * mt * t2
        let d = t2 * t
        return CGPoint(
            x: a * p0.x + b * p1.x + c * p2.x + d * p3.x,
            y: a * p0.y + b * p1.y + c * p2.y + d * p3.y
        )
    }

    // MARK: - Glossy Logo

    private var glossyLogo: some View {
        Image("airx_logo")
            .resizable()
            .scaledToFit()
            .frame(width: width)
            .shadow(color: purpleColor.opacity(0.25), radius: 12, x: 0, y: 6)
            .shadow(color: pinkColor.opacity(0.15), radius: 20, x: 4, y: 8)
            .overlay(
                LinearGradient(
                    stops: [
                        .init(color: .white.opacity(0.0), location: sheenOffset - 0.15),
                        .init(color: .white.opacity(0.35), location: sheenOffset),
                        .init(color: .white.opacity(0.0), location: sheenOffset + 0.15)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .mask(
                    Image("airx_logo")
                        .resizable()
                        .scaledToFit()
                )
            )
            .scaleEffect(logoScale)
            .opacity(logoOpacity)
    }

    // MARK: - Animations

    private func startAnimations() {
        guard isAnimated else {
            appeared = true
            logoScale = 1
            logoOpacity = 1
            sheenOffset = 1.2
            swooshProgress = 1
            return
        }

        // Entrance: scale up + fade in
        withAnimation(.spring(response: 0.7, dampingFraction: 0.75)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        // Swoosh trail fires after logo appears
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            swooshOpacity = 1.0
            swooshGlowOpacity = 1.0
            withAnimation(.easeInOut(duration: compact ? 0.8 : 1.2)) {
                swooshProgress = 1.0
            }
            // Fade out the swoosh trail after it completes
            withAnimation(.easeOut(duration: 0.6).delay(compact ? 0.8 : 1.2)) {
                swooshOpacity = 0
            }
            withAnimation(.easeOut(duration: 1.0).delay(compact ? 0.8 : 1.2)) {
                swooshGlowOpacity = 0
            }
        }

        // Caption fade in
        withAnimation(.easeIn(duration: 0.4).delay(0.5)) {
            appeared = true
        }

        // Sheen sweep after swoosh completes
        withAnimation(.easeInOut(duration: 1.0).delay(1.6)) {
            sheenOffset = 1.2
        }

        // Repeating swoosh + sheen every 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            startRepeatingEffects()
        }

        // Gentle glow pulse
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            glowPulse = 0.7
        }
    }

    private func startRepeatingEffects() {
        // Reset and replay swoosh
        swooshProgress = 0
        swooshOpacity = 1.0
        swooshGlowOpacity = 1.0

        withAnimation(.easeInOut(duration: 1.2)) {
            swooshProgress = 1.0
        }
        withAnimation(.easeOut(duration: 0.6).delay(1.2)) {
            swooshOpacity = 0
        }
        withAnimation(.easeOut(duration: 1.0).delay(1.2)) {
            swooshGlowOpacity = 0
        }

        // Sheen follows the swoosh
        sheenOffset = -1.2
        withAnimation(.easeInOut(duration: 1.0).delay(1.4)) {
            sheenOffset = 1.2
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            startRepeatingEffects()
        }
    }
}



// MARK: - Inline Logo (nav bars, receipts — text-based, no image)

struct AirXInlineLogo: View {
    var size: CGFloat = 22

    private let purpleColor = Color(red: 0.47, green: 0.19, blue: 0.68)
    private let pinkColor   = Color(red: 1.0,  green: 0.25, blue: 0.76)

    var body: some View {
        HStack(spacing: -size * 0.05) {
            Text("air")
                .font(.system(size: size, weight: .bold, design: .rounded))
                .italic()
                .foregroundColor(purpleColor)

            Text("X")
                .font(.system(size: size * 1.35, weight: .black, design: .rounded))
                .italic()
                .foregroundColor(pinkColor)
                .offset(y: -size * 0.04)
        }
    }
}

// MARK: - Previews

#Preview("Full Logo") {
    ZStack {
        Color.white.ignoresSafeArea()
        AirXLogoView(width: 280, caption: "GLOBAL TRANSFERS, REFINED")
    }
}

#Preview("Compact") {
    AirXInlineLogo(size: 24)
        .padding()
}
