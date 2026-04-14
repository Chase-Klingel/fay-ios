import Testing
import Foundation
@testable import fay

@Suite("AppointmentsViewModel")
@MainActor
struct AppointmentsViewModelTests {

    private func makeAuthStore(token: String? = "test-token") -> AuthStore {
        let store = AuthStore(
            authService: MockAuthService(),
            appointmentService: MockAppointmentService(),
            keychain: KeychainHelper(service: "com.test.\(UUID().uuidString)", account: "token")
        )
        if let token {
            store.signIn(with: AuthToken(value: token))
        }
        return store
    }

    private func makeVM(
        appointmentService: some AppointmentService,
        authStore: AuthStore
    ) -> AppointmentsViewModel {
        AppointmentsViewModel(
            appointmentService: appointmentService,
            authStore: authStore,
            now: { .testReference }
        )
    }

    // MARK: - Load success

    @Test("load success transitions state to loaded")
    func loadSuccess() async {
        let appts = [Appointment.make(status: .scheduled, daysFromReference: 1)]
        let authStore = makeAuthStore()
        let vm = makeVM(appointmentService: MockAppointmentService(appointments: appts), authStore: authStore)
        await vm.loadAppointments()

        if case .loaded(let result) = vm.state {
            #expect(result.count == 1)
        } else {
            Issue.record("Expected .loaded state")
        }
    }

    @Test("load with empty response transitions to loaded with empty array")
    func loadEmpty() async {
        let authStore = makeAuthStore()
        let vm = makeVM(appointmentService: MockAppointmentService(appointments: []), authStore: authStore)
        await vm.loadAppointments()
        #expect(vm.state.value?.isEmpty == true)
    }

    // MARK: - Load failure

    @Test("load failure transitions state to failed")
    func loadFailure() async {
        let authStore = makeAuthStore()
        let vm = makeVM(appointmentService: MockAppointmentService(error: NetworkError.noConnection), authStore: authStore)
        await vm.loadAppointments()

        if case .failed = vm.state { } else {
            Issue.record("Expected .failed state")
        }
        #expect(vm.errorMessage != nil)
    }

    @Test("401 unauthorized causes signOut on AuthStore")
    func unauthorizedSignsOut() async {
        let authStore = makeAuthStore()
        #expect(authStore.isAuthenticated == true)

        let vm = makeVM(appointmentService: MockAppointmentService(error: NetworkError.unauthorized), authStore: authStore)
        await vm.loadAppointments()

        #expect(authStore.isAuthenticated == false)
    }

    // MARK: - No token

    @Test("load does nothing when no token is present")
    func loadWithoutToken() async {
        let authStore = makeAuthStore(token: nil)
        let vm = makeVM(appointmentService: MockAppointmentService(), authStore: authStore)
        await vm.loadAppointments()

        if case .idle = vm.state { } else {
            Issue.record("Expected state to remain .idle when no token")
        }
    }

    // MARK: - Tab selection

    @Test("default tab is upcoming")
    func defaultTabIsUpcoming() {
        let authStore = makeAuthStore()
        let vm = makeVM(appointmentService: MockAppointmentService(), authStore: authStore)
        #expect(vm.selectedTab == .upcoming)
    }

    @Test("visibleAppointments changes with selectedTab")
    func visibleAppointmentsChangesWithTab() {
        let upcoming = Appointment.make(status: .scheduled, daysFromReference: 1)
        let past = Appointment.make(status: .completed, daysFromReference: -1)
        let authStore = makeAuthStore()
        let vm = makeVM(
            appointmentService: MockAppointmentService(appointments: [upcoming, past]),
            authStore: authStore
        )
        vm.state = .loaded([upcoming, past])

        vm.selectedTab = .upcoming
        #expect(vm.visibleAppointments.allSatisfy { $0.status == .scheduled && $0.start > .testReference })

        vm.selectedTab = .past
        #expect(vm.visibleAppointments.allSatisfy { $0.status != .scheduled || $0.start <= .testReference })
    }
}
