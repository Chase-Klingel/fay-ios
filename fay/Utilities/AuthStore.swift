//
//  AuthStore.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation
import Observation

/// The single source of truth for authentication state.
@Observable
@MainActor
final class AuthStore {

    // MARK: - Dependencies (protocol-typed for testability)

    let authService: any AuthService
    let appointmentService: any AppointmentService

    // MARK: - Auth state

    /// The current JWT, if the user is signed in.
    private(set) var token: String?

    /// `true` when the user has a valid stored token.
    var isAuthenticated: Bool { token != nil }

    // MARK: - Private

    private let keychain: KeychainHelper

    // MARK: - Init

    /// Creates an `AuthStore`, restoring any previously saved session from the Keychain.
    init(
        authService: any AuthService,
        appointmentService: any AppointmentService,
        keychain: KeychainHelper = KeychainHelper()
    ) {
        self.authService = authService
        self.appointmentService = appointmentService
        self.keychain = keychain
        self.token = keychain.read()
    }

    // MARK: - Public API

    /// Persists a token and marks the user as authenticated.
    func signIn(with token: AuthToken) {
        self.token = token.value
        keychain.save(token.value)
    }

    /// Clears the token and removes it from the Keychain.
    func signOut() {
        token = nil
        keychain.delete()
    }
}
