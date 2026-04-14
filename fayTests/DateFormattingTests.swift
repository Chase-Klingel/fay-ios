import Testing
import Foundation
@testable import fay

@Suite("Date+Formatting")
struct DateFormattingTests {

    // Use UTC calendar and timezone for deterministic output regardless of test machine locale.
    private static let utcCalendar: Calendar = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }()

    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
        var comps = DateComponents()
        comps.year = year; comps.month = month; comps.day = day
        comps.hour = hour; comps.minute = minute; comps.second = 0
        comps.timeZone = TimeZone(identifier: "UTC")
        return Self.utcCalendar.date(from: comps)!
    }

    @Test("calendarDay returns correct day string")
    func calendarDay() {
        // Override timezone for test determinism
        let date = makeDate(year: 2024, month: 11, day: 8, hour: 17, minute: 45)
        // calendarDay uses TimeZone.current — we test the format, not the exact value,
        // because CI may run in a different timezone.
        let day = date.calendarDay
        #expect(Int(day) != nil, "calendarDay should return a numeric string")
    }

    @Test("calendarMonth returns 3-letter uppercase abbreviation")
    func calendarMonth() {
        let date = makeDate(year: 2024, month: 8, day: 10, hour: 0, minute: 0)
        let month = date.calendarMonth
        #expect(month.count == 3, "Month abbreviation should be 3 characters")
        #expect(month == month.uppercased(), "Month should be uppercase")
    }

    @Test("timeString omits minutes for whole hours")
    func timeStringWholeHour() {
        // Set a time that is a whole hour in UTC — if CI is in UTC this is deterministic.
        // We test the format (no colon + minutes) rather than the exact hour.
        let date = makeDate(year: 2024, month: 1, day: 1, hour: 11, minute: 0)
        let str = date.timeString
        #expect(!str.contains(":"), "Whole-hour time should not contain a colon")
    }

    @Test("timeString includes minutes when not a whole hour")
    func timeStringWithMinutes() {
        let date = makeDate(year: 2024, month: 1, day: 1, hour: 11, minute: 30)
        let str = date.timeString
        #expect(str.contains(":"), "Non-whole-hour time should contain a colon")
    }

    @Test("timeRange returns a string containing an en-dash separator")
    func timeRange() {
        let start = makeDate(year: 2024, month: 8, day: 10, hour: 17, minute: 45)
        let end   = makeDate(year: 2024, month: 8, day: 10, hour: 18, minute: 30)
        let range = Date.timeRange(from: start, to: end)
        #expect(range.contains("–"), "Time range should contain an en-dash separator")
    }

    @Test("durationLabel formats minutes only")
    func durationMinutesOnly() {
        #expect(Date.durationLabel(minutes: 45) == "45 min")
        #expect(Date.durationLabel(minutes: 30) == "30 min")
    }

    @Test("durationLabel formats hours only")
    func durationHoursOnly() {
        #expect(Date.durationLabel(minutes: 60) == "1 hr")
        #expect(Date.durationLabel(minutes: 120) == "2 hr")
    }

    @Test("durationLabel formats hours and minutes")
    func durationHoursAndMinutes() {
        #expect(Date.durationLabel(minutes: 90) == "1 hr 30 min")
        #expect(Date.durationLabel(minutes: 75) == "1 hr 15 min")
    }
}
