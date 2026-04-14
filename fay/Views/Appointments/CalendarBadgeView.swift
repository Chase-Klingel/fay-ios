//
//  CalendarBadgeView.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import SwiftUI

/// A 48×48 calendar badge displaying month and day for an appointment.
///
/// The badge uses two colour variants depending on whether the appointment
/// is upcoming or past, matching the Figma design token spec.
struct CalendarBadgeView: View {

    let date: Date
    let isUpcoming: Bool

    @ScaledMetric(relativeTo: .body) private var badgeSize: CGFloat = FaySpacing.calendarBadgeSize

    // MARK: - Private

    private var badgeBackground: Color {
        isUpcoming ? FayColor.surfaceAccent : FayColor.surfaceNeutral
    }

    private var monthColor: Color {
        isUpcoming ? FayColor.primary : FayColor.textPrimary
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            monthStrip
            dayNumber
        }
        .frame(width: badgeSize, height: badgeSize)
        .clipShape(RoundedRectangle(cornerRadius: FaySpacing.calendarBadgeCornerRadius))
    }

    // MARK: - Subviews

    private var monthStrip: some View {
        Text(date.calendarMonth)
            .font(FayFont.eyebrow)
            .kerning(FayFont.eyebrowKerning)
            .foregroundStyle(monthColor)
            .padding(.vertical, 3)
            .frame(maxWidth: .infinity)
            .background(badgeBackground)
    }

    private var dayNumber: some View {
        Text(date.calendarDay)
            .font(FayFont.calendarDay)
            .foregroundStyle(FayColor.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FayColor.surfaceFaint)
    }
}
