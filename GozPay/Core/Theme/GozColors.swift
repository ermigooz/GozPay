//
//  GozColors.swift
//  GozPay
//
//  Goozam Technologies Premium Brand Color System
//

import SwiftUI

struct GozColors {
    // MARK: - Primary Brand Colors
    static let primaryPurple = Color(hex: "673DE6")
    static let primaryDark = Color(hex: "5025D1")
    static let primaryLight = Color(hex: "EBE4FF")
    static let primaryMid = Color(hex: "7B52F5")
    
    // MARK: - Secondary / Accent Colors
    static let accentPurple = Color(hex: "8C85FF")
    static let deepPurple = Color(hex: "2F1C6A")
    static let softLavender = Color(hex: "D5DFFF")
    static let neon = Color(hex: "A78BFA")
    static let electricBlue = Color(hex: "6366F1")
    static let aurora = Color(hex: "818CF8")
    static let airXWordmarkTop = Color(hex: "7A2CA8")
    static let airXWordmarkBottom = Color(hex: "33106F")
    static let airXSwooshStart = Color(hex: "B10F7E")
    static let airXSwooshMid = Color(hex: "D61A8D")
    static let airXSwooshEnd = Color(hex: "FF6A9D")
    
    // MARK: - Functional Colors
    static let success = Color(hex: "10B981")
    static let successLight = Color(hex: "D1FAE5")
    static let warning = Color(hex: "F59E0B")
    static let warningLight = Color(hex: "FEF3C7")
    static let danger = Color(hex: "EF4444")
    static let dangerLight = Color(hex: "FEE2E2")
    static let info = Color(hex: "3B82F6")
    static let infoLight = Color(hex: "DBEAFE")
    
    // MARK: - Neutrals
    static let dark = Color(hex: "0F0F14")
    static let darkSecondary = Color(hex: "1A1A2E")
    static let gray = Color(hex: "6B7280")
    static let grayLight = Color(hex: "9CA3AF")
    static let border = Color(hex: "E5E7EB")
    static let backgroundLight = Color(hex: "F5F3FF")
    static let backgroundWarm = Color(hex: "FAFAF9")
    static let white = Color.white
    static let offWhite = Color(hex: "F8F7FF")
    
    // MARK: - Premium Gradients
    static let primaryGradient = LinearGradient(
        colors: [Color(hex: "7C3AED"), Color(hex: "4F46E5"), Color(hex: "6366F1")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentGradient = LinearGradient(
        colors: [Color(hex: "A78BFA"), Color(hex: "7C3AED")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let splashGradient = LinearGradient(
        colors: [Color(hex: "0F0F14"), Color(hex: "1E1145"), Color(hex: "2D1B69"), Color(hex: "4C1D95")],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cardGradient = LinearGradient(
        colors: [primaryPurple.opacity(0.06), accentPurple.opacity(0.02)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let goldGradient = LinearGradient(
        colors: [Color(hex: "F59E0B"), Color(hex: "FBBF24"), Color(hex: "FDE68A")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let auroraGradient = LinearGradient(
        colors: [Color(hex: "6366F1"), Color(hex: "8B5CF6"), Color(hex: "A78BFA"), Color(hex: "C4B5FD")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let meshGradient = LinearGradient(
        colors: [Color(hex: "4F46E5").opacity(0.8), Color(hex: "7C3AED").opacity(0.6), Color(hex: "A78BFA").opacity(0.4)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let glassGradient = LinearGradient(
        colors: [Color.white.opacity(0.25), Color.white.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let successGradient = LinearGradient(
        colors: [Color(hex: "10B981"), Color(hex: "059669")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let darkCardGradient = LinearGradient(
        colors: [Color(hex: "1E1145"), Color(hex: "2D1B69")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
