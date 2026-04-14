//
//  FayFont.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// The Fay design system typography scale, extracted 1:1 from the Figma spec.
enum FayFont {

    // MARK: - Headings

    /// Manrope ExtraBold 24px — page titles (e.g. "Appointments").
    static let h1 = Font.custom("Manrope-ExtraBold", size: 24)

    // MARK: - Body

    /// Manrope Bold 14px — time ranges, button labels, tab segment labels.
    static let smallBodyBold = Font.custom("Manrope-Bold", size: 14)

    /// Manrope Medium 12px — appointment descriptions, secondary copy.
    static let captionMedium = Font.custom("Manrope-Medium", size: 12)

    // MARK: - Special

    /// Manrope SemiBold 12px, tracked, uppercased — month label inside calendar badge.
    ///
    /// The `uppercased()` modifier and `kerning` are applied at the call site
    /// because SwiftUI's `Font` type does not carry text-transform or letter-spacing.
    static let eyebrow = Font.custom("Manrope-SemiBold", size: 12)
    /// Kerning value to pair with `eyebrow` (8.33% of 12px ≈ 1 pt).
    static let eyebrowKerning: CGFloat = 1.0

    /// Manrope SemiBold 18px — day number inside calendar badge.
    static let calendarDay = Font.custom("Manrope-SemiBold", size: 18)

    // MARK: - Tab bar

    /// Manrope ExtraBold 10px — selected tab label.
    static let tabLabelActive = Font.custom("Manrope-ExtraBold", size: 10)

    /// Manrope SemiBold 10px — unselected tab label.
    static let tabLabelInactive = Font.custom("Manrope-SemiBold", size: 10)
}
