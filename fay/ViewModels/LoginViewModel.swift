//
//  LoginViewModel.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation
import Observation

/// Manages the state and business logic for the login screen.
@Observable
@MainActor
final class LoginViewModel {

    // MARK: - Input bindings

    var username: String = ""
    var password: String = ""

    // MARK: - View state

    /// Drives the sign-in button's loading indicator and disabled state.
    var state: ViewState<Void> = .idle

    /// Convenience accessor for the current error message, if any.
    var errorMessage: String? {
        guard case .failed(let error) = state else { return nil }
        if case .unauthorized = error as? NetworkError {
            return "Invalid username or password. Please try again."
        }
        return (error as? NetworkError)?.errorDescription ?? error.localizedDescription
    }

    /// `true` while a sign-in request is in flight.
    var isLoading: Bool { state.isLoading }

    /// The sign-in button is enabled only when both fields are non-empty and not loading.
    var canSubmit: Bool {
        !username.trimmingCharacters(in: .whitespaces).isEmpty &&
        !password.isEmpty &&
        !isLoading
    }

    // MARK: - Validation

    enum ValidationError: LocalizedError {
        case emptyFields
        var errorDescription: String? { "Please enter your username and password." }
    }

    // MARK: - Dependencies

    private let authService: any AuthService
    private let authStore: AuthStore

    // MARK: - Init

    init(authService: any AuthService, authStore: AuthStore) {
        self.authService = authService
        self.authStore = authStore
    }

    // MARK: - Actions

    /// Attempts to sign in with the current `username` and `password`.
    func signIn() async {
        guard canSubmit else {
            state = .failed(ValidationError.emptyFields)
            return
        }
        state = .loading

        do {
            let token = try await authService.signIn(
                username: username.trimmingCharacters(in: .whitespaces),
                password: password
            )
            authStore.signIn(with: token)
            state = .loaded(())
        } catch {
            state = .failed(error)
        }
    }
}
