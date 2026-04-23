//
//  GengyunProminentButtonStyle.swift
//  farm
//

import SwiftUI

struct GengyunProminentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(GengyunAppearance.pingFang(17, weight: .medium))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(GengyunAppearance.accentBlue.opacity(configuration.isPressed ? 0.88 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
