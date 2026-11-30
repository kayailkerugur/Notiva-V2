//
//  SplashView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 1.05.2026.
//

import SwiftUI

struct SplashView: View {
    @State private var animate = false
    @State private var showContent = false
    @State private var isExiting = false

    let onFinished: () -> Void

    var body: some View {
        ZStack {
            background
            ambientOrbs
            floatingGlassCards

            VStack(spacing: 26) {
                logo
                title
                subtitle
            }
            .scaleEffect(isExiting ? 1.08 : 1)
            .opacity(isExiting ? 0 : 1)
        }
        .onAppear {
            startAnimation()
        }
    }

    private var background: some View {
        ZStack {
            ColorConstants.appBackground
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    ColorConstants.accent.opacity(0.16),
                    ColorConstants.note.opacity(0.12),
                    ColorConstants.appBackground
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
    }

    private var ambientOrbs: some View {
        ZStack {
            Circle()
                .fill(ColorConstants.accent.opacity(0.22))
                .frame(width: 260, height: 260)
                .blur(radius: 70)
                .offset(x: animate ? -120 : -80, y: animate ? -230 : -190)

            Circle()
                .fill(ColorConstants.note.opacity(0.18))
                .frame(width: 280, height: 280)
                .blur(radius: 80)
                .offset(x: animate ? 130 : 90, y: animate ? 220 : 180)
        }
        .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: animate)
    }

    private var floatingGlassCards: some View {
        ZStack {
            ForEach(0..<6, id: \.self) { index in
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(
                        width: index.isMultiple(of: 2) ? 76 : 54,
                        height: index.isMultiple(of: 2) ? 46 : 54
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    }
                    .rotationEffect(.degrees(animate ? Double(index * 8) : Double(index * -6)))
                    .offset(
                        x: cardOffset(index).x,
                        y: cardOffset(index).y
                    )
                    .opacity(showContent ? 0.55 : 0)
                    .animation(.easeInOut(duration: 1.1).delay(Double(index) * 0.05), value: showContent)
            }
        }
    }

    private var logo: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: 118, height: 118)
                .overlay {
                    Circle()
                        .stroke(Color.white.opacity(0.22), lineWidth: 1)
                }
                .shadow(color: ColorConstants.accent.opacity(0.18), radius: 28, y: 12)

            Circle()
                .fill(ColorConstants.accent.opacity(0.12))
                .frame(width: 82, height: 82)

            Image(systemName: "sparkles")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(ColorConstants.accent)
        }
        .scaleEffect(showContent ? 1 : 0.72)
        .opacity(showContent ? 1 : 0)
        .animation(.spring(response: 0.62, dampingFraction: 0.74), value: showContent)
    }

    private var title: some View {
        Text("Notiva")
            .font(.customPlayballRegular(size: 50))
            .foregroundStyle(ColorConstants.primaryText)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 16)
            .animation(.easeOut(duration: 0.55).delay(0.18), value: showContent)
    }

    private var subtitle: some View {
        Text("app.tagline")
            .font(FontConstants.subheadline)
            .foregroundStyle(ColorConstants.secondaryText)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 42)
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 18)
            .animation(.easeOut(duration: 0.55).delay(0.28), value: showContent)
    }

    private func cardOffset(_ index: Int) -> CGPoint {
        let positions: [CGPoint] = [
            CGPoint(x: -130, y: -210),
            CGPoint(x: 128, y: -150),
            CGPoint(x: -115, y: 185),
            CGPoint(x: 128, y: 210),
            CGPoint(x: -34, y: -285),
            CGPoint(x: 42, y: 288)
        ]

        let point = positions[index]

        return CGPoint(
            x: animate ? point.x : point.x * 0.72,
            y: animate ? point.y : point.y * 0.72
        )
    }

    private func startAnimation() {
        animate = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            showContent = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.55) {
            withAnimation(.easeInOut(duration: 0.45)) {
                isExiting = true
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            onFinished()
        }
    }
}
