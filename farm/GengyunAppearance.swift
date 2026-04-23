//
//  GengyunAppearance.swift
//  farm
//

import SwiftUI
import UIKit

enum GengyunAppearance {
    /// 主按钮：蓝底白字
    static let accentBlue = Color(red: 0.0, green: 0.48, blue: 1.0)
    static let background = Color.white
    static let primaryText = Color.black

    static func pingFang(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let mapped: String = switch weight {
        case .ultraLight: "PingFangSC-Ultralight"
        case .thin: "PingFangSC-Thin"
        case .light: "PingFangSC-Light"
        case .regular: "PingFangSC-Regular"
        case .medium: "PingFangSC-Medium"
        case .semibold: "PingFangSC-Semibold"
        case .bold: "PingFangSC-Semibold"
        case .heavy, .black: "PingFangSC-Semibold"
        default: "PingFangSC-Regular"
        }
        return .custom(mapped, size: size)
    }
}

struct GengyunFontModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.font(GengyunAppearance.pingFang(17, weight: .regular))
    }
}

extension View {
    func gengyunBodyFont() -> some View {
        modifier(GengyunFontModifier())
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var value: UInt64 = 0
        let scanned = Scanner(string: cleaned).scanHexInt64(&value)
        let validLength = cleaned.count == 6 || cleaned.count == 8
        guard scanned, validLength else {
            self = GengyunAppearance.accentBlue
            return
        }
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }

    func toHexRGB() -> String {
        #if canImport(UIKit)
        let ui = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard ui.getRed(&r, green: &g, blue: &b, alpha: &a) else {
            return "#007AFF"
        }
        return String(format: "#%02X%02X%02X", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
        #else
        return "#000000"
        #endif
    }
}
