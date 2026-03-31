//
//  SplashView.swift
//  GozPay
//
//  Premium light splash with AirX branding
//

import SwiftUI

struct SplashView: View {
    @State private var logoScale: CGFloat = 0.84
    @State private var logoOpacity: Double = 0
    @State private var bottomOpacity: Double = 0
    @State private var orbOffset1 = CGSize(width: -110, height: -210)
    @State private var orbOffset2 = CGSize(width: 130, height: 150)
    @State private var orbOffset3 = CGSize(width: -40, height: 130)
    @State private var orbOpacity: Double = 0

    var onComplete: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FCFBFF"), Color(hex: "F1EDFF"), Color(hex: "FFF6FB")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            auroraOrbs

            VStack(spacing: 0) {
                Spacer()

                AirXLogoView(
                    width: 320,
                    caption: "GLOBAL TRANSFERS, REFINED"
                )
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                Spacer()

                VStack(spacing: 6) {
                    Text("Powered by")
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(GozColors.grayLight)

                    Text("GOOZAM TECHNOLOGIES")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(4)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [GozColors.gray, GozColors.grayLight],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                .opacity(bottomOpacity)
                .padding(.bottom, 50)
            }
            .padding(.horizontal, 24)
        }
        .onAppear(perform: startAnimations)
    }

    private var auroraOrbs: some View {
        ZStack {
            Circle()
                .fill(GozColors.airXWordmarkTop.opacity(0.14))
                .frame(width: 260, height: 260)
                .blur(radius: 88)
                .offset(orbOffset1)
                .opacity(orbOpacity)

            Circle()
                .fill(GozColors.airXSwooshEnd.opacity(0.12))
                .frame(width: 220, height: 220)
                .blur(radius: 80)
                .offset(orbOffset2)
                .opacity(orbOpacity)

            Circle()
                .fill(GozColors.electricBlue.opacity(0.08))
                .frame(width: 190, height: 190)
                .blur(radius: 72)
                .offset(orbOffset3)
                .opacity(orbOpacity)
        }
    }

    private func startAnimations() {
        withAnimation(.easeIn(duration: 1.0)) {
            orbOpacity = 1
        }

        withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
            orbOffset1 = CGSize(width: 90, height: -120)
            orbOffset2 = CGSize(width: -90, height: 70)
            orbOffset3 = CGSize(width: 60, height: -40)
        }

        withAnimation(.spring(response: 0.95, dampingFraction: 0.8).delay(0.15)) {
            logoScale = 1
            logoOpacity = 1
        }

        withAnimation(.easeIn(duration: 0.5).delay(1.0)) {
            bottomOpacity = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            onComplete()
        }
    }
}

#Preview {
    SplashView(onComplete: {})
}
