//
//  Date+Formatting.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation

extension Date {

    // MARK: - Calendar badge

    /// The abbreviated month string in the user's current locale (e.g. "NOV").
    var calendarMonth: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"
        formatter.timeZone = .current
        return formatter.string(from: self).uppercased()
    }

    /// The day-of-month number as a string (e.g. "8").
    var calendarDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        formatter.timeZone = .current
        return formatter.string(from: self)
    }

    // MARK: - Time range

    /// Formats a start–end range using the user's current timezone.
    ///
    /// Output example: "11:00 AM – 12:00 PM"
    static func timeRange(from start: Date, to end: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = .current
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"

        let startStr = start.timeString
        let endStr = end.timeString
        return "\(startStr) – \(endStr)"
    }

    /// A concise time string that omits minutes when they are zero.
    ///
    /// Examples: "11 AM", "11:30 AM", "1 PM"
    var timeString: String {
        let calendar = Calendar.current
        let comps = calendar.dateComponents(in: .current, from: self)
        let hasMinutes = (comps.minute ?? 0) != 0

        let formatter = DateFormatter()
        formatter.timeZone = .current
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        formatter.dateFormat = hasMinutes ? "h:mm a" : "h a"
        return formatter.string(from: self)
    }

    // MARK: - Duration

    /// Human-readable duration label (e.g. "45 min", "1 hr", "1 hr 30 min").
    static func durationLabel(minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        switch (hours, mins) {
        case (0, let m): return "\(m) min"
        case (let h, 0): return "\(h) hr"
        case (let h, let m): return "\(h) hr \(m) min"
        }
    }
}
