//
//  AppointmentsViewModel.swift
//  fay
//
//  Created by Chase Klingel on 4/13/26.
//

import Foundation
import Observation

/// Manages the state and grouping logic for the appointments screen.
@Observable
@MainActor
final class AppointmentsViewModel {

    // MARK: - View state

    var state: ViewState<[Appointment]> = .idle

    // MARK: - Tab selection

    enum Tab: String, CaseIterable {
        case upcoming = "Upcoming"
        case past = "Past"
    }

    var selectedTab: Tab = .upcoming

    // MARK: - Computed groupings

    /// Appointments that are scheduled and have not yet started, sorted earliest first.
    var upcomingAppointments: [Appointment] {
        guard case .loaded(let all) = state else { return [] }
        let now = now()
        return all
            .filter { $0.status == .scheduled && $0.start > now }
            .sorted { $0.start < $1.start }
    }

    /// All other appointments (past, cancelled, completed, or unknown), most recent first.
    var pastAppointments: [Appointment] {
        guard case .loaded(let all) = state else { return [] }
        let now = now()
        return all
            .filter { $0.status != .scheduled || $0.start <= now }
            .sorted { $0.start > $1.start }
    }

    /// The ID of the first upcoming appointment — only this card shows the "Join" button.
    var firstUpcomingId: String? {
        upcomingAppointments.first?.id
    }

    /// The list currently shown based on `selectedTab`.
    var visibleAppointments: [Appointment] {
        switch selectedTab {
        case .upcoming: return upcomingAppointments
        case .past: return pastAppointments
        }
    }

    var isLoading: Bool { state.isLoading }
    var errorMessage: String? {
        guard case .failed(let error) = state else { return nil }
        return (error as? NetworkError)?.errorDescription ?? error.localizedDescription
    }

    // MARK: - Provider name

    /// The hardcoded provider name as specified in the exercise requirements.
    static let providerName = "Jane Williams, RD"

    // MARK: - Dependencies

    private let appointmentService: any AppointmentService
    private let authStore: AuthStore
    private let now: () -> Date

    // MARK: - Init

    init(
        appointmentService: any AppointmentService,
        authStore: AuthStore,
        now: @escaping () -> Date = Date.init
    ) {
        self.appointmentService = appointmentService
        self.authStore = authStore
        self.now = now
    }

    // MARK: - Actions

    /// Fetches appointments from the API. Handles 401 by signing the user out.
    func loadAppointments() async {
        guard let token = authStore.token else { return }
        state = .loading

        do {
            let appointments = try await appointmentService.fetchAppointments(token: token)
            state = .loaded(appointments)
        } catch NetworkError.unauthorized {
            authStore.signOut()
        } catch {
            state = .failed(error)
        }
    }

    /// Retries a failed load.
    func retry() async {
        await loadAppointments()
    }
}
