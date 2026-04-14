//
//  FayColor.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// The Fay design system color palette, extracted 1:1 from the Figma spec.
enum FayColor {

    // MARK: - Brand

    /// `#6874E8` — the Fay brand indigo.
    /// Used for: primary buttons, active tab indicators, upcoming appointment month labels.
    static let primary = Color(hex: "#6874E8")

    // MARK: - Text

    /// `#262626` — near-black. Used for primary body text and headings.
    static let textPrimary = Color(hex: "#262626")

    /// `#737373` — medium grey. Used for secondary/supporting text.
    static let textSecondary = Color(hex: "#737373")

    // MARK: - Surfaces

    /// `#FFFFFF` — pure white. Card and screen backgrounds.
    static let surface = Color(hex: "#FFFFFF")

    /// `#FAFAFA` — near-white. Used as the top-strip fill on calendar badges.
    static let surfaceFaint = Color(hex: "#FAFAFA")

    /// `#F5F5F5` — light grey. Background of calendar badges for past appointments.
    static let surfaceNeutral = Color(hex: "#F5F5F5")

    /// `#EEF3FF` — soft blue. Background of calendar badges for upcoming appointments.
    static let surfaceAccent = Color(hex: "#EEF3FF")

    // MARK: - Borders & Dividers

    /// `#E5E5E5` — light grey. Card borders, tab dividers, "New" button border.
    static let border = Color(hex: "#E5E5E5")

    // MARK: - Semantic

    /// Error red for inline validation messages.
    static let error = Color.red
}

// MARK: - Color hex initialiser

extension Color {
    /// Initialises a `Color` from a CSS-style hex string (e.g. `"#6874E8"`).
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b, a: UInt64
        switch hex.count {
        case 6:
            (r, g, b, a) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF, 255)
        case 8:
            (r, g, b, a) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b, a) = (0, 0, 0, 255)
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
