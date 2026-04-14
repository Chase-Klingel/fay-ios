import Foundation
@testable import fay

/// A test double for `AppointmentService`.
struct MockAppointmentService: AppointmentService {

    enum Behaviour {
        case success([Appointment])
        case failure(Error)
    }

    let behaviour: Behaviour

    init(appointments: [Appointment] = []) {
        self.behaviour = .success(appointments)
    }

    init(error: Error) {
        self.behaviour = .failure(error)
    }

    func fetchAppointments(token: String) async throws -> [Appointment] {
        switch behaviour {
        case .success(let appts): return appts
        case .failure(let error): throw error
        }
    }
}

// MARK: - Appointment factory helpers for tests

extension Appointment {
    /// Creates an appointment whose start is offset from a fixed reference date.
    /// Using a fixed reference (not `Date()`) ensures tests are deterministic.
    static func make(
        id: String = UUID().uuidString,
        status: AppointmentStatus = .scheduled,
        daysFromReference: Int = 1,
        referenceDate: Date = .testReference
    ) -> Appointment {
        let start = Calendar.current.date(
            byAdding: .day, value: daysFromReference, to: referenceDate
        )!
        let end = Calendar.current.date(byAdding: .hour, value: 1, to: start)!
        return Appointment(
            appointmentId: id,
            patientId: "1",
            providerId: "100",
            status: status,
            appointmentType: "Follow-up",
            start: start,
            end: end,
            durationInMinutes: 60,
            recurrenceType: "Weekly"
        )
    }
}

extension Date {
    /// A fixed reference date used in tests so results are not time-sensitive.
    /// 2024-01-15 12:00:00 UTC
    static let testReference = Date(timeIntervalSince1970: 1_705_320_000)
}
