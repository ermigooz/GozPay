//
//  GozShapes.swift
//  GozPay
//
//  Premium shape, shadow, and glassmorphism system for GozPay
//

import SwiftUI

struct GozShapes {
    // MARK: - Corner Radii
    static let radiusSmall: CGFloat = 10
    static let radiusMedium: CGFloat = 14
    static let radiusLarge: CGFloat = 20
    static let radiusXL: CGFloat = 28
    static let radiusXXL: CGFloat = 36
    static let radiusFull: CGFloat = 100
    
    // MARK: - Shadows
    static func cardShadow() -> some ViewModifier { CardShadow() }
    static func elevatedShadow() -> some ViewModifier { ElevatedShadow() }
    static func deepShadow() -> some ViewModifier { DeepShadow() }
    static func glowShadow() -> some ViewModifier { GlowShadow() }
    
    // MARK: - Spacing
    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 16
    static let spacingL: CGFloat = 24
    static let spacingXL: CGFloat = 32
    static let spacingXXL: CGFloat = 48
}

// MARK: - Shadow Modifiers
struct CardShadow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: Color(hex: "4F46E5").opacity(0.08), radius: 16, x: 0, y: 6)
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }
}

struct ElevatedShadow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: Color(hex: "7C3AED").opacity(0.18), radius: 24, x: 0, y: 12)
            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}

struct DeepShadow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: Color(hex: "4F46E5").opacity(0.25), radius: 32, x: 0, y: 16)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct GlowShadow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: Color(hex: "7C3AED").opacity(0.4), radius: 20, x: 0, y: 0)
            .shadow(color: Color(hex: "A78BFA").opacity(0.2), radius: 40, x: 0, y: 0)
    }
}

// MARK: - Glassmorphism Modifier
struct GlassMorphism: ViewModifier {
    var cornerRadius: CGFloat = GozShapes.radiusLarge
    var opacity: Double = 0.7
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                        .opacity(opacity)
                    
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(GozColors.glassGradient)
                    
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.3), Color.white.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.8
                        )
                }
            )
    }
}

// MARK: - Animated Shimmer
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [.clear, Color.white.opacity(0.12), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .rotationEffect(.degrees(25))
                .offset(x: phase)
                .mask(content)
            )
            .onAppear {
                withAnimation(.linear(duration: 2.5).repeatForever(autoreverses: false)) {
                    phase = 400
                }
            }
    }
}

// MARK: - Noise Texture Overlay
struct NoiseOverlay: View {
    var opacity: Double = 0.03
    
    var body: some View {
        Canvas { context, size in
            for _ in 0..<Int(size.width * size.height * 0.01) {
                let x = CGFloat.random(in: 0...size.width)
                let y = CGFloat.random(in: 0...size.height)
                let rect = CGRect(x: x, y: y, width: 1, height: 1)
                context.fill(Path(rect), with: .color(.white.opacity(Double.random(in: 0...1))))
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }
}

// MARK: - Tinted Glassmorphism
struct TintedGlassMorphism: ViewModifier {
    var tint: Color
    var cornerRadius: CGFloat = GozShapes.radiusLarge
    var opacity: Double = 0.7
    
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                        .opacity(opacity)
                    
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [tint.opacity(0.15), tint.opacity(0.03)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [tint.opacity(0.3), Color.white.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.8
                        )
                }
            )
    }
}

// MARK: - Status Accent Bar
struct StatusAccentBar: ViewModifier {
    var color: Color
    var width: CGFloat = 3
    
    func body(content: Content) -> some View {
        HStack(spacing: 0) {
            RoundedRectangle(cornerRadius: width / 2)
                .fill(color)
                .frame(width: width)
                .padding(.vertical, 8)
            
            content
        }
    }
}

// MARK: - Celebration Canvas (Confetti)
struct CelebrationCanvas: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var isActive = false
    
    struct ConfettiParticle: Identifiable {
        let id = UUID()
        var x: CGFloat
        var y: CGFloat
        var rotation: Double
        var scale: CGFloat
        var color: Color
        var shape: Int // 0 = circle, 1 = rect, 2 = triangle
    }
    
    var body: some View {
        Canvas { context, size in
            for particle in particles {
                let rect = CGRect(x: particle.x, y: particle.y, width: 8 * particle.scale, height: 8 * particle.scale)
                context.opacity = Double(max(0, 1.0 - particle.y / size.height))
                
                switch particle.shape {
                case 0:
                    context.fill(Circle().path(in: rect), with: .color(particle.color))
                case 1:
                    let transform = CGAffineTransform(rotationAngle: CGFloat(particle.rotation))
                    let path = Rectangle().path(in: rect).applying(transform)
                    context.fill(path, with: .color(particle.color))
                default:
                    let path = Path { p in
                        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
                        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
                        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
                        p.closeSubpath()
                    }
                    context.fill(path, with: .color(particle.color))
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            generateParticles()
        }
    }
    
    private func generateParticles() {
        let colors: [Color] = [
            GozColors.primaryPurple, GozColors.accentPurple, GozColors.success,
            GozColors.warning, Color(hex: "FBBF24"), GozColors.electricBlue
        ]
        
        for _ in 0..<50 {
            let particle = ConfettiParticle(
                x: CGFloat.random(in: 0...400),
                y: CGFloat.random(in: -50...0),
                rotation: Double.random(in: 0...360),
                scale: CGFloat.random(in: 0.6...1.4),
                color: colors.randomElement() ?? GozColors.primaryPurple,
                shape: Int.random(in: 0...2)
            )
            particles.append(particle)
        }
        
        // Animate particles falling
        withAnimation(.linear(duration: 3)) {
            for i in particles.indices {
                particles[i].y += CGFloat.random(in: 400...800)
                particles[i].x += CGFloat.random(in: -60...60)
                particles[i].rotation += Double.random(in: 180...720)
            }
        }
    }
}

// MARK: - View Extensions
extension View {
    func gozCardShadow() -> some View {
        modifier(CardShadow())
    }
    
    func gozElevatedShadow() -> some View {
        modifier(ElevatedShadow())
    }
    
    func gozDeepShadow() -> some View {
        modifier(DeepShadow())
    }
    
    func gozGlowShadow() -> some View {
        modifier(GlowShadow())
    }
    
    func gozGlass(cornerRadius: CGFloat = GozShapes.radiusLarge, opacity: Double = 0.7) -> some View {
        modifier(GlassMorphism(cornerRadius: cornerRadius, opacity: opacity))
    }
    
    func gozShimmer() -> some View {
        modifier(ShimmerModifier())
    }
    
    func gozCard() -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                    .fill(GozColors.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                            .stroke(GozColors.border.opacity(0.3), lineWidth: 0.5)
                    )
            )
            .gozCardShadow()
    }
    
    func gozPremiumCard() -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                        .fill(GozColors.white)
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                        .fill(GozColors.cardGradient)
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                        .stroke(
                            LinearGradient(
                                colors: [GozColors.primaryPurple.opacity(0.1), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .gozElevatedShadow()
    }
    
    func gozTintedGlass(tint: Color, cornerRadius: CGFloat = GozShapes.radiusLarge) -> some View {
        modifier(TintedGlassMorphism(tint: tint, cornerRadius: cornerRadius))
    }
    
    func gozStatusAccent(color: Color) -> some View {
        modifier(StatusAccentBar(color: color))
    }
    
    func gozGoldPremiumCard() -> some View {
        self
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                        .fill(GozColors.white)
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "FFFBEB").opacity(0.6), Color(hex: "FEF3C7").opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: "F59E0B").opacity(0.4), Color(hex: "FBBF24").opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            )
            .shadow(color: Color(hex: "F59E0B").opacity(0.15), radius: 16, x: 0, y: 6)
    }
}

// MARK: - Flag Image View
/// Displays a country flag from the asset catalog with consistent styling.
/// Usage: FlagImage("US") or FlagImage("US", size: 32)
struct FlagImage: View {
    let countryCode: String
    var size: CGFloat = 24
    
    init(_ countryCode: String, size: CGFloat = 24) {
        self.countryCode = countryCode
        self.size = size
    }
    
    var body: some View {
        Image(SendingCountry.flagImageName(for: countryCode))
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size * 0.7)
            .clipShape(RoundedRectangle(cornerRadius: 3))
            .overlay(
                RoundedRectangle(cornerRadius: 3)
                    .stroke(Color.black.opacity(0.08), lineWidth: 0.5)
            )
    }
}
