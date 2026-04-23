//
//  ExperienceRingView.swift
//  farm
//

import SwiftUI

/// 圆形内自下而上填充；外圈描边。中心显示本级完成百分比。
struct ExperienceRingView: View {
    var progress: Double
    var percentText: String
    var size: CGFloat = 168
    var ringWidth: CGFloat = 10

    var body: some View {
        let inner = size - ringWidth * 2
        let p = CGFloat(min(1, max(0, progress)))

        return ZStack {
            Circle()
                .stroke(Color.black.opacity(0.1), lineWidth: ringWidth)

            ZStack(alignment: .bottom) {
                Circle()
                    .fill(Color.black.opacity(0.05))
                    .frame(width: inner, height: inner)

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [GengyunAppearance.accentBlue.opacity(0.78), GengyunAppearance.accentBlue],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .frame(width: inner, height: inner * p)
            }
            .frame(width: inner, height: inner)
            .clipShape(Circle())

            Text(percentText)
                .font(GengyunAppearance.pingFang(24, weight: .semibold))
                .foregroundStyle(GengyunAppearance.primaryText)
                .shadow(color: .white.opacity(0.85), radius: 1, y: 0.5)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("本级进度 \(percentText)")
    }
}

#Preview {
    ExperienceRingView(progress: 0.42, percentText: "42%")
        .padding()
}
