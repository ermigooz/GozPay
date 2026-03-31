//
//  GozTypography.swift
//  GozPay
//
//  Typography system for GozPay
//

import SwiftUI

struct GozTypography {
    // MARK: - Display
    static func displayLarge() -> Font {
        .system(size: 34, weight: .bold, design: .rounded)
    }
    
    static func displayMedium() -> Font {
        .system(size: 28, weight: .bold, design: .rounded)
    }
    
    // MARK: - Headings
    static func heading1() -> Font {
        .system(size: 24, weight: .bold, design: .rounded)
    }
    
    static func heading2() -> Font {
        .system(size: 20, weight: .semibold, design: .rounded)
    }
    
    static func heading3() -> Font {
        .system(size: 17, weight: .semibold, design: .rounded)
    }
    
    // MARK: - Body
    static func bodyLarge() -> Font {
        .system(size: 17, weight: .regular, design: .rounded)
    }
    
    static func bodyMedium() -> Font {
        .system(size: 15, weight: .regular, design: .rounded)
    }
    
    static func bodySmall() -> Font {
        .system(size: 13, weight: .regular, design: .rounded)
    }
    
    // MARK: - Labels
    static func labelLarge() -> Font {
        .system(size: 15, weight: .semibold, design: .rounded)
    }
    
    static func labelMedium() -> Font {
        .system(size: 13, weight: .medium, design: .rounded)
    }
    
    static func labelSmall() -> Font {
        .system(size: 11, weight: .medium, design: .rounded)
    }
    
    // MARK: - Special
    static func currency() -> Font {
        .system(size: 40, weight: .bold, design: .monospaced)
    }
    
    static func currencySmall() -> Font {
        .system(size: 24, weight: .semibold, design: .monospaced)
    }
    
    static func caption() -> Font {
        .system(size: 12, weight: .regular, design: .rounded)
    }
}
