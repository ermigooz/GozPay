//
//  SkeletonView.swift
//  GozPay
//
//  Skeleton shimmer loading placeholders for content loading states
//

import SwiftUI

// MARK: - Skeleton Shape

struct SkeletonShape: View {
    var width: CGFloat? = nil
    var height: CGFloat = 16
    var cornerRadius: CGFloat = 8
    
    @State private var shimmerPhase: CGFloat = -200
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color(hex: "E8E5F0"))
            .frame(width: width, height: height)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.white.opacity(0.4), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .offset(x: shimmerPhase)
                    .mask(RoundedRectangle(cornerRadius: cornerRadius))
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    shimmerPhase = 400
                }
            }
    }
}

// MARK: - Skeleton Bank Rate Card

struct SkeletonBankRateCard: View {
    var body: some View {
        HStack(spacing: 14) {
            SkeletonShape(width: 44, height: 44, cornerRadius: 12)
            
            VStack(alignment: .leading, spacing: 6) {
                SkeletonShape(width: 120, height: 14)
                SkeletonShape(width: 80, height: 10)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                SkeletonShape(width: 70, height: 16)
                SkeletonShape(width: 90, height: 10)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusLarge)
                .fill(Color.white)
        )
        .padding(.horizontal, 24)
    }
}

// MARK: - Skeleton Transaction Row

struct SkeletonTransactionRow: View {
    var body: some View {
        HStack(spacing: 14) {
            SkeletonShape(width: 44, height: 44, cornerRadius: 22)
            
            VStack(alignment: .leading, spacing: 6) {
                SkeletonShape(width: 130, height: 14)
                SkeletonShape(width: 100, height: 10)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                SkeletonShape(width: 60, height: 14)
                SkeletonShape(width: 70, height: 10)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }
}

// MARK: - Skeleton Recipient Row

struct SkeletonRecipientRow: View {
    var body: some View {
        HStack(spacing: 14) {
            SkeletonShape(width: 48, height: 48, cornerRadius: 24)
            
            VStack(alignment: .leading, spacing: 6) {
                SkeletonShape(width: 120, height: 14)
                SkeletonShape(width: 160, height: 10)
            }
            
            Spacer()
            
            SkeletonShape(width: 36, height: 36, cornerRadius: 18)
        }
        .padding(16)
    }
}

// MARK: - Skeleton Home Hero Card

struct SkeletonHeroCard: View {
    var body: some View {
        VStack(spacing: 16) {
            SkeletonShape(width: 100, height: 12)
            SkeletonShape(width: 180, height: 32)
            SkeletonShape(width: 140, height: 14)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(
            RoundedRectangle(cornerRadius: GozShapes.radiusXL)
                .fill(Color.white.opacity(0.6))
        )
        .padding(.horizontal, 24)
    }
}

// MARK: - Empty State View

struct GozEmptyState: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.06))
                    .frame(width: 100, height: 100)
                
                Circle()
                    .fill(GozColors.primaryPurple.opacity(0.04))
                    .frame(width: 80, height: 80)
                
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [GozColors.primaryPurple.opacity(0.6), GozColors.accentPurple.opacity(0.4)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                
                Text(message)
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            if let actionTitle, let action {
                Button {
                    action()
                } label: {
                    HStack(spacing: 8) {
                        Text(actionTitle)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        Capsule().fill(GozColors.primaryGradient)
                    )
                    .shadow(color: GozColors.primaryPurple.opacity(0.2), radius: 8, y: 4)
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

// MARK: - Error State View

struct GozErrorState: View {
    let message: String
    var onRetry: (() -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(GozColors.danger.opacity(0.08))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundColor(GozColors.danger.opacity(0.6))
            }
            
            VStack(spacing: 6) {
                Text("Something went wrong")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(GozColors.dark)
                
                Text(message)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundColor(GozColors.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            if let onRetry {
                Button {
                    onRetry()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Try Again")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                    .foregroundColor(GozColors.primaryPurple)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: GozColors.primaryPurple.opacity(0.12), radius: 8, y: 3)
                    )
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview("Skeletons") {
    ScrollView {
        VStack(spacing: 16) {
            SkeletonHeroCard()
            SkeletonBankRateCard()
            SkeletonBankRateCard()
            SkeletonTransactionRow()
            SkeletonTransactionRow()
        }
    }
    .background(Color(hex: "F8F7FF"))
}

#Preview("States") {
    VStack(spacing: 32) {
        GozEmptyState(
            icon: "paperplane",
            title: "No transfers yet",
            message: "Send your first transfer to Ethiopia",
            actionTitle: "Send Money",
            action: {}
        )
        
        GozErrorState(
            message: "Unable to load exchange rates. Check your connection.",
            onRetry: {}
        )
    }
}
