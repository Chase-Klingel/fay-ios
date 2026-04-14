//
//  CalendarService.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import EventKit

/// Manages all interactions with the system Calendar via EventKit.
@MainActor
final class CalendarService {

    static let shared = CalendarService()

    let store = EKEventStore()

    // MARK: - Authorization

    var authorizationStatus: EKAuthorizationStatus {
        EKEventStore.authorizationStatus(for: .event)
    }

    var isAuthorized: Bool {
        authorizationStatus == .fullAccess
    }

    /// Requests full calendar access. Returns `true` if granted.
    func requestAccess() async -> Bool {
        (try? await store.requestFullAccessToEvents()) ?? false
    }

    // MARK: - Event creation

    /// Builds a pre-populated `EKEvent` from an appointment.
    func event(for appointment: Appointment) -> EKEvent {
        let event = EKEvent(eventStore: store)
        event.title = "\(appointment.appointmentType) with \(AppointmentsViewModel.providerName)"
        event.startDate = appointment.start
        event.endDate = appointment.end
        event.calendar = store.defaultCalendarForNewEvents
        event.notes = "Scheduled via Fay Health"
        return event
    }
}
