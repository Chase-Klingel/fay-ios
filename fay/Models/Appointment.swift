//
//  Appointment.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation

/// A single appointment returned by `GET /appointments`.
struct Appointment: Identifiable, Codable, Sendable, Equatable {
    /// Stable unique identifier — used as `id` for `Identifiable` conformance.
    let appointmentId: String
    let patientId: String
    let providerId: String
    let status: AppointmentStatus
    let appointmentType: String
    let start: Date
    let end: Date
    let durationInMinutes: Int
    let recurrenceType: String

    // MARK: Identifiable

    var id: String { appointmentId }
}

// MARK: - AppointmentStatus

/// The lifecycle state of an appointment.
enum AppointmentStatus: String, Codable, Sendable, Equatable {
    case scheduled = "Scheduled"
    case cancelled = "Cancelled"
    case completed = "Completed"
    /// Catch-all for any future statuses the API may introduce.
    case unknown

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = AppointmentStatus(rawValue: raw) ?? .unknown
    }
}

// MARK: - API response envelope

/// The top-level JSON envelope from `GET /appointments`.
struct AppointmentsResponse: Decodable, Sendable {
    let appointments: [Appointment]
}
