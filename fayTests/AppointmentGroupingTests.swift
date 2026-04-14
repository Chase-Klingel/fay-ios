import Testing
import Foundation
@testable import fay

/// Tests the grouping + sorting logic in `AppointmentsViewModel` in isolation,
/// using a fixed reference date so results are never time-sensitive.
@Suite("Appointment grouping")
@MainActor
struct AppointmentGroupingTests {

    // All dates are relative to this fixed reference so tests are deterministic.
    // testReference = 2024-01-15 12:00:00 UTC
    private let now = Date.testReference

    private func makeViewModel(appointments: [Appointment]) -> AppointmentsViewModel {
        let authStore = AuthStore(
            authService: MockAuthService(),
            appointmentService: MockAppointmentService(appointments: appointments),
            keychain: KeychainHelper(service: "com.test.\(UUID().uuidString)", account: "token")
        )
        authStore.signIn(with: AuthToken(value: "tok"))
        let vm = AppointmentsViewModel(
            appointmentService: MockAppointmentService(appointments: appointments),
            authStore: authStore,
            now: { .testReference }
        )
        vm.state = .loaded(appointments)
        return vm
    }

    // MARK: - Upcoming

    @Test("scheduled future appointments appear in upcoming")
    func scheduledFutureIsUpcoming() {
        let appt = Appointment.make(status: .scheduled, daysFromReference: 1)
        let vm = makeViewModel(appointments: [appt])
        #expect(vm.upcomingAppointments.contains { $0.id == appt.id })
        #expect(!vm.pastAppointments.contains { $0.id == appt.id })
    }

    @Test("upcoming appointments are sorted ascending")
    func upcomingAscending() {
        let a = Appointment.make(id: "a", status: .scheduled, daysFromReference: 5)
        let b = Appointment.make(id: "b", status: .scheduled, daysFromReference: 2)
        let c = Appointment.make(id: "c", status: .scheduled, daysFromReference: 8)
        let vm = makeViewModel(appointments: [a, b, c])
        let ids = vm.upcomingAppointments.map(\.id)
        #expect(ids == ["b", "a", "c"])
    }

    @Test("first upcoming appointment has its ID returned by firstUpcomingId")
    func firstUpcomingId() {
        let soon = Appointment.make(id: "soon", status: .scheduled, daysFromReference: 1)
        let later = Appointment.make(id: "later", status: .scheduled, daysFromReference: 7)
        let vm = makeViewModel(appointments: [later, soon])
        #expect(vm.firstUpcomingId == "soon")
    }

    // MARK: - Past

    @Test("scheduled appointments with past start date appear in past")
    func scheduledPastIsPast() {
        let appt = Appointment.make(status: .scheduled, daysFromReference: -3)
        let vm = makeViewModel(appointments: [appt])
        #expect(vm.pastAppointments.contains { $0.id == appt.id })
        #expect(!vm.upcomingAppointments.contains { $0.id == appt.id })
    }

    @Test("cancelled appointments appear in past regardless of date")
    func cancelledFutureIsPast() {
        let appt = Appointment.make(status: .cancelled, daysFromReference: 10)
        let vm = makeViewModel(appointments: [appt])
        #expect(vm.pastAppointments.contains { $0.id == appt.id })
        #expect(!vm.upcomingAppointments.contains { $0.id == appt.id })
    }

    @Test("completed appointments appear in past")
    func completedIsPast() {
        let appt = Appointment.make(status: .completed, daysFromReference: -7)
        let vm = makeViewModel(appointments: [appt])
        #expect(vm.pastAppointments.contains { $0.id == appt.id })
    }

    @Test("past appointments are sorted descending (most recent first)")
    func pastDescending() {
        let a = Appointment.make(id: "a", status: .completed, daysFromReference: -1)
        let b = Appointment.make(id: "b", status: .completed, daysFromReference: -5)
        let c = Appointment.make(id: "c", status: .completed, daysFromReference: -3)
        let vm = makeViewModel(appointments: [a, b, c])
        let ids = vm.pastAppointments.map(\.id)
        #expect(ids == ["a", "c", "b"])
    }

    // MARK: - Edge cases

    @Test("empty list produces empty upcoming and past")
    func emptyList() {
        let vm = makeViewModel(appointments: [])
        #expect(vm.upcomingAppointments.isEmpty)
        #expect(vm.pastAppointments.isEmpty)
        #expect(vm.firstUpcomingId == nil)
    }

    @Test("all upcoming — past list is empty")
    func allUpcoming() {
        let appts = (1...3).map { Appointment.make(status: .scheduled, daysFromReference: $0) }
        let vm = makeViewModel(appointments: appts)
        #expect(vm.pastAppointments.isEmpty)
        #expect(vm.upcomingAppointments.count == 3)
    }

    @Test("all past — upcoming list is empty")
    func allPast() {
        let appts = (1...3).map { Appointment.make(status: .completed, daysFromReference: -$0) }
        let vm = makeViewModel(appointments: appts)
        #expect(vm.upcomingAppointments.isEmpty)
        #expect(vm.pastAppointments.count == 3)
    }
}
