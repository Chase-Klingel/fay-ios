//
//  FaySpacing.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import CoreGraphics

/// The Fay design system spacing and geometry constants.
enum FaySpacing {

    // MARK: - Screen-level

    /// Horizontal padding applied to the scrollable card list (24 pt).
    static let screenHorizontal: CGFloat = 24

    // MARK: - Cards

    /// Internal padding on all sides of an appointment card (16 pt).
    static let cardPadding: CGFloat = 16

    /// Corner radius of appointment cards (16 pt).
    static let cardCornerRadius: CGFloat = 16

    /// Vertical gap between stacked appointment cards (16 pt).
    static let cardGap: CGFloat = 16

    /// Shadow values for the highlighted (first upcoming) appointment card.
    static let cardShadowColor: CGFloat = 0.10   // opacity
    static let cardShadowRadius: CGFloat = 12
    static let cardShadowY: CGFloat = 4

    // MARK: - Calendar badge

    /// Width and height of the square calendar badge (48 pt).
    static let calendarBadgeSize: CGFloat = 48

    /// Corner radius of the calendar badge (4 pt).
    static let calendarBadgeCornerRadius: CGFloat = 4

    /// Height of the white top-strip inside the calendar badge (18 pt).
    static let calendarBadgeStripHeight: CGFloat = 18

    // MARK: - Buttons

    /// Corner radius of the "Join appointment" and login primary buttons (8 pt).
    static let buttonCornerRadius: CGFloat = 8

    /// Horizontal padding inside primary buttons (16 pt).
    static let buttonHorizontalPadding: CGFloat = 16

    /// Vertical padding inside primary buttons (11.5 pt).
    static let buttonVerticalPadding: CGFloat = 11.5

    // MARK: - Tab bar

    /// Total height of the custom tab bar (56 pt).
    static let tabBarHeight: CGFloat = 56

    // MARK: - Navigation header

    /// Vertical spacing between the header title row and the tab switcher (0 pt — flush).
    static let headerBottomSpacing: CGFloat = 0
}
