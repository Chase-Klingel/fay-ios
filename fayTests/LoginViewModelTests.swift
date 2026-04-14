import Foundation
import Testing
@testable import fay

@Suite("LoginViewModel")
@MainActor
struct LoginViewModelTests {

    // MARK: - Helpers

    private func makeAuthStore(service: any AuthService = MockAuthService()) -> AuthStore {
        AuthStore(
            authService: service,
            appointmentService: MockAppointmentService(),
            keychain: KeychainHelper(service: "com.test.\(UUID().uuidString)", account: "token")
        )
    }

    private func makeViewModel(
        authService: any AuthService = MockAuthService(),
        authStore: AuthStore? = nil
    ) -> LoginViewModel {
        let store = authStore ?? makeAuthStore(service: authService)
        return LoginViewModel(authService: authService, authStore: store)
    }

    // MARK: - canSubmit

    @Test("canSubmit is false when username is empty")
    func canSubmitEmptyUsername() {
        let vm = makeViewModel()
        vm.username = ""
        vm.password = "12345"
        #expect(vm.canSubmit == false)
    }

    @Test("canSubmit is false when password is empty")
    func canSubmitEmptyPassword() {
        let vm = makeViewModel()
        vm.username = "john"
        vm.password = ""
        #expect(vm.canSubmit == false)
    }

    @Test("canSubmit is false when username is only whitespace")
    func canSubmitWhitespaceUsername() {
        let vm = makeViewModel()
        vm.username = "   "
        vm.password = "12345"
        #expect(vm.canSubmit == false)
    }

    @Test("canSubmit is true with valid username and password")
    func canSubmitValid() {
        let vm = makeViewModel()
        vm.username = "john"
        vm.password = "12345"
        #expect(vm.canSubmit == true)
    }

    // MARK: - Sign-in success

    @Test("successful sign-in sets state to loaded and updates AuthStore")
    func signInSuccess() async {
        let authStore = makeAuthStore()
        let vm = makeViewModel(
            authService: MockAuthService(token: "abc123"),
            authStore: authStore
        )
        vm.username = "john"
        vm.password = "12345"

        await vm.signIn()

        #expect(authStore.isAuthenticated == true)
        #expect(authStore.token == "abc123")
        if case .loaded = vm.state { } else {
            Issue.record("Expected .loaded state after successful sign-in")
        }
    }

    // MARK: - Sign-in failure

    @Test("unauthorized error sets failed state with correct message")
    func signInUnauthorized() async {
        let vm = makeViewModel(authService: MockAuthService(error: NetworkError.unauthorized))
        vm.username = "wrong"
        vm.password = "wrong"

        await vm.signIn()

        if case .failed(let error) = vm.state {
            #expect((error as? NetworkError) == .unauthorized)
        } else {
            Issue.record("Expected .failed state for unauthorized error")
        }
        #expect(vm.errorMessage != nil)
    }

    @Test("network error sets failed state")
    func signInNetworkError() async {
        let vm = makeViewModel(authService: MockAuthService(error: NetworkError.noConnection))
        vm.username = "john"
        vm.password = "12345"

        await vm.signIn()

        if case .failed = vm.state { } else {
            Issue.record("Expected .failed state for network error")
        }
    }

    // MARK: - Loading state

    @Test("canSubmit is false while loading")
    func canSubmitWhileLoading() async {
        let vm = makeViewModel()
        vm.username = "john"
        vm.password = "12345"
        vm.state = .loading
        #expect(vm.canSubmit == false)
    }

    // MARK: - Error message

    @Test("errorMessage is nil when not in failed state")
    func errorMessageNilWhenNotFailed() {
        let vm = makeViewModel()
        #expect(vm.errorMessage == nil)
        vm.state = .loading
        #expect(vm.errorMessage == nil)
    }
}

// MARK: - NetworkError Equatable for testing

extension NetworkError: @retroactive Equatable {
    public static func == (lhs: NetworkError, rhs: NetworkError) -> Bool {
        switch (lhs, rhs) {
        case (.unauthorized, .unauthorized): return true
        case (.noConnection, .noConnection): return true
        case (.server(let a), .server(let b)): return a == b
        default: return false
        }
    }
}
